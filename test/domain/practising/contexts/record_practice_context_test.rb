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
    class RecordPracticeContextTest < ActiveSupport::TestCase
      class InMemorySignInRepository < Authentication::Ports::SignInRepository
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

      class InMemoryTunebookRepository < Music::Ports::TunebookRepository
        include OwnedTunebooks

        attr_reader :recorded

        def initialize(tunes = [])
          @tunes = tunes.each_with_object({}) { |t, h| h[t.id] = t }
        end

        def record_practice(tunebook_id, tune_id, last_practised:, confidence:)
          original = @tunes.fetch(tune_id)
          updated = Music::Tune.new(
            id: original.id,
            title: original.title,
            last_practised: last_practised,
            confidence: confidence
          )
          @tunes[tune_id] = updated
          @recorded = { tunebook_id: tunebook_id, tune_id: tune_id, last_practised: last_practised, confidence: confidence }
          updated
        end
      end

      class InMemorySuggestionHistoryRepository < Practising::Ports::SuggestionHistoryRepository
        def initialize(initial = {})
          @store = Hash.new { |h, k| h[k] = [] }.merge(initial)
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
        @tune = Music::Tune.new(id: 7, title: "The Kesh Jig", confidence: 2)
        @tunebook = Music::Tunebook.new(id: 3, tunes: [ @tune ])
        @musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hash")
        @sign_in = Authentication::SignIn.new(id: 10, musician: @musician)
        @sign_in_repo = InMemorySignInRepository.new(@sign_in)
        @tunebook_repo = InMemoryTunebookRepository.new([ @tune ])
        @tunebook = @tunebook_repo.own(@musician, @tunebook)
        @history_repo = InMemorySuggestionHistoryRepository.new(10 => [ 7 ])
        @clock = -> { Time.utc(2026, 12, 10, 9, 30, 0) }
      end

      test "enforces precondition that Musician must be signed in" do
        context = RecordPracticeContext.new(
          sign_in_repository: InMemorySignInRepository.new(nil),
          tunebook_repository: @tunebook_repo,
          suggestion_history_repository: @history_repo,
          clock: @clock
        )

        assert_raises(Practising::ContractError) { context.call(tune_id: 7) }
      end

      test "enforces UC06 OCL precondition that the Tune must have been suggested in the current SignIn" do
        empty_history = InMemorySuggestionHistoryRepository.new
        context = RecordPracticeContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo,
          suggestion_history_repository: empty_history,
          clock: @clock
        )

        assert_raises(Practising::ContractError) { context.call(tune_id: 7) }
      end

      test "basic flow records Last Practised and leaves Confidence unchanged when omitted" do
        context = RecordPracticeContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo,
          suggestion_history_repository: @history_repo,
          clock: @clock
        )

        result = context.call(tune_id: 7)

        assert result.success?
        assert_equal "2026-12-10T09:30:00Z", result.tune.last_practised
        assert_equal 2, result.tune.confidence
      end

      test "alternative flow A1 records Last Practised and replaces Confidence when supplied" do
        context = RecordPracticeContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo,
          suggestion_history_repository: @history_repo,
          clock: @clock
        )

        result = context.call(tune_id: 7, confidence: 3)

        assert result.success?
        assert_equal "2026-12-10T09:30:00Z", result.tune.last_practised
        assert_equal 3, result.tune.confidence
      end

      test "rejects invalid confidence outside 1..3" do
        context = RecordPracticeContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo,
          suggestion_history_repository: @history_repo,
          clock: @clock
        )

        assert_raises(Practising::ContractError) { context.call(tune_id: 7, confidence: 5) }
      end
    end
  end
end
