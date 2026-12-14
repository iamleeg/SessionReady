# SessionReady: keep up regular practice on the tunes you play in sessions.
# Copyright (C) 2026 Graham Lee
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU Affero General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU Affero General Public License for more details.
#
# You should have received a copy of the GNU Affero General Public License
# along with this program.  If not, see <https://www.gnu.org/licenses/>.

require "test_helper"
require "support/owned_tunebooks"

module Practising
  module Contexts
    class ViewSuggestedTuneContextTest < ActiveSupport::TestCase
      class InMemorySignInRepository < Authentication::Ports::SignInRepository
        attr_accessor :current_sign_in

        def initialize(sign_in = nil)
          @current_sign_in = sign_in
        end

        def create_for(musician)
          @current_sign_in = Authentication::SignIn.new(id: 1, musician: musician)
        end

        def current
          @current_sign_in
        end

        def clear
          @current_sign_in = nil
        end
      end

      class InMemorySuggestionHistoryRepository < Practising::Ports::SuggestionHistoryRepository
        def initialize
          @store = Hash.new { |h, k| h[k] = [] }
        end

        def suggested_tune_ids(sign_in_id)
          @store[sign_in_id].dup
        end

        def record_suggestion(sign_in_id, tune_id)
          @store[sign_in_id] << tune_id unless @store[sign_in_id].include?(tune_id)
        end

        def clear(sign_in_id)
          @store.delete(sign_in_id)
        end
      end

      setup do
        @tunebook_repo = OwnedTunebookRepository.new
        @history_repo = InMemorySuggestionHistoryRepository.new
        @clock = -> { Time.utc(2026, 12, 9, 12, 0, 0) }
      end

      test "enforces UC05 OCL precondition SignIn.allInstances()->notEmpty()" do
        sign_in_repo = InMemorySignInRepository.new(nil)
        context = ViewSuggestedTuneContext.new(
          sign_in_repository: sign_in_repo,
          tunebook_repository: @tunebook_repo,
          suggestion_history_repository: @history_repo,
          clock: @clock
        )

        assert_raises(Practising::ContractError) { context.call }
      end

      test "alternative flow A1 returns empty_tunebook when the Musician's Tunebook has no Tunes" do
        musician = Authentication::Musician.new(
          id: 1,
          username: "fiddler",
          credentials: "hash"
        )
        @tunebook_repo.own(musician, Music::Tunebook.new(id: 1, tunes: []))
        sign_in_repo = InMemorySignInRepository.new(Authentication::SignIn.new(id: 10, musician: musician))
        context = ViewSuggestedTuneContext.new(
          sign_in_repository: sign_in_repo,
          tunebook_repository: @tunebook_repo,
          suggestion_history_repository: @history_repo,
          clock: @clock
        )

        result = context.call

        assert result.empty_tunebook?
        refute result.success?
        assert_nil result.suggestion
        assert_nil result.tune
      end

      test "basic flow returns a Suggestion referencing a Tune in the Musician's Tunebook and records it in history" do
        tune = Music::Tune.new(id: 7, title: "The Kesh Jig", key_tonic: "G", key_mode: "major", tune_type: "jig")
        musician = Authentication::Musician.new(
          id: 1,
          username: "fiddler",
          credentials: "hash"
        )
        @tunebook_repo.own(musician, Music::Tunebook.new(id: 1, tunes: [ tune ]))
        sign_in = Authentication::SignIn.new(id: 10, musician: musician)
        sign_in_repo = InMemorySignInRepository.new(sign_in)
        context = ViewSuggestedTuneContext.new(
          sign_in_repository: sign_in_repo,
          tunebook_repository: @tunebook_repo,
          suggestion_history_repository: @history_repo,
          rng: Random.new(1),
          clock: @clock
        )

        result = context.call

        assert result.success?
        assert_equal tune, result.tune
        assert_equal sign_in, result.suggestion.sign_in
        assert_equal [ 7 ], @history_repo.suggested_tune_ids(10)
      end

      test "avoids repeating already-suggested Tunes in the same SignIn and resets once all have been suggested" do
        tunes = [
          Music::Tune.new(id: 1, title: "The Kesh Jig"),
          Music::Tune.new(id: 2, title: "Cooley's"),
          Music::Tune.new(id: 3, title: "Drowsy Maggie")
        ]
        musician = Authentication::Musician.new(
          id: 1,
          username: "fiddler",
          credentials: "hash"
        )
        @tunebook_repo.own(musician, Music::Tunebook.new(id: 1, tunes: tunes))
        sign_in_repo = InMemorySignInRepository.new(Authentication::SignIn.new(id: 10, musician: musician))
        context = ViewSuggestedTuneContext.new(
          sign_in_repository: sign_in_repo,
          tunebook_repository: @tunebook_repo,
          suggestion_history_repository: @history_repo,
          rng: Random.new(99),
          clock: @clock
        )

        first_cycle = 3.times.map { context.call.tune.id }
        assert_equal [ 1, 2, 3 ], first_cycle.sort

        fourth = context.call.tune.id
        assert_includes [ 1, 2, 3 ], fourth
        assert_not_equal first_cycle.last, fourth
        assert_equal [ fourth ], @history_repo.suggested_tune_ids(10)
      end

      test "strictly alternates between two Tunes in a 2-Tune Tunebook" do
        tunes = [
          Music::Tune.new(id: 1, title: "The Kesh Jig"),
          Music::Tune.new(id: 2, title: "Cooley's")
        ]
        musician = Authentication::Musician.new(
          id: 1,
          username: "fiddler",
          credentials: "hash"
        )
        @tunebook_repo.own(musician, Music::Tunebook.new(id: 1, tunes: tunes))
        sign_in_repo = InMemorySignInRepository.new(Authentication::SignIn.new(id: 10, musician: musician))
        context = ViewSuggestedTuneContext.new(
          sign_in_repository: sign_in_repo,
          tunebook_repository: @tunebook_repo,
          suggestion_history_repository: @history_repo,
          rng: Random.new(42),
          clock: @clock
        )

        sequence = 6.times.map { context.call.tune.id }
        sequence.each_cons(2) do |prev_id, next_id|
          assert_not_equal prev_id, next_id, "Expected 2-Tune Tunebook to alternate, got #{sequence.inspect}"
        end
      end

      test "repeats the single Tune when the Tunebook contains only one Tune" do
        only_tune = Music::Tune.new(id: 1, title: "The Kesh Jig")
        musician = Authentication::Musician.new(
          id: 1,
          username: "fiddler",
          credentials: "hash"
        )
        @tunebook_repo.own(musician, Music::Tunebook.new(id: 1, tunes: [ only_tune ]))
        sign_in_repo = InMemorySignInRepository.new(Authentication::SignIn.new(id: 10, musician: musician))
        context = ViewSuggestedTuneContext.new(
          sign_in_repository: sign_in_repo,
          tunebook_repository: @tunebook_repo,
          suggestion_history_repository: @history_repo,
          rng: Random.new(42),
          clock: @clock
        )

        assert_equal 1, context.call.tune.id
        assert_equal 1, context.call.tune.id
      end
    end
  end
end
