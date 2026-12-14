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
    class DiscloseDotsContextTest < ActiveSupport::TestCase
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
        @tunebook_repo = OwnedTunebookRepository.new
        @dots = "G3 GAB|ABA ABd|edd gdd|edB dBA|G3 GAB|ABA ABd|edd gdB|AGF G3|"
        @tune = Music::Tune.new(id: 7, title: "The Kesh Jig", key_tonic: "G", key_mode: "major", beats_per_bar: 6, beat_unit: 8, dots: @dots)
        @no_dots_tune = Music::Tune.new(id: 8, title: "Mystery Reel")
        @tunebook = Music::Tunebook.new(id: 3, tunes: [ @tune, @no_dots_tune ])
        @musician = Authentication::Musician.new(id: 1, username: "fiddler", credentials: "hash")
        @tunebook_repo.own(@musician, @tunebook)
        @sign_in = Authentication::SignIn.new(id: 10, musician: @musician)
        @sign_in_repo = InMemorySignInRepository.new(@sign_in)
        @history_repo = InMemorySuggestionHistoryRepository.new(10 => [ 7, 8 ])
      end

      test "enforces signed-in precondition" do
        context = DiscloseDotsContext.new(
          sign_in_repository: InMemorySignInRepository.new(nil),
          tunebook_repository: @tunebook_repo,
          suggestion_history_repository: @history_repo
        )

        assert_raises(Practising::ContractError) { context.call(tune_id: 7, scope: DisclosureScope::PREVIEW) }
      end

      test "enforces precondition that Tune must be currently suggested" do
        context = DiscloseDotsContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo,
          suggestion_history_repository: InMemorySuggestionHistoryRepository.new
        )

        assert_raises(Practising::ContractError) { context.call(tune_id: 7, scope: DisclosureScope::PREVIEW) }
      end

      test "enforces precondition that Tune must have ABC Notation" do
        context = DiscloseDotsContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo,
          suggestion_history_repository: @history_repo
        )

        assert_raises(Practising::ContractError) { context.call(tune_id: 8, scope: DisclosureScope::PREVIEW) }
      end

      test "discloses first four bars for preview scope and full score for full scope" do
        context = DiscloseDotsContext.new(
          sign_in_repository: @sign_in_repo,
          tunebook_repository: @tunebook_repo,
          suggestion_history_repository: @history_repo
        )

        preview = context.call(tune_id: 7, scope: DisclosureScope::PREVIEW)
        assert preview.success?
        assert_equal "G3 GAB|ABA ABd|edd gdd|edB dBA|", preview.dots
        assert_includes preview.renderable_abc, "K:Gmaj"

        full = context.call(tune_id: 7, scope: DisclosureScope::FULL)
        assert full.success?
        assert_equal @dots, full.dots
      end
    end
  end
end
