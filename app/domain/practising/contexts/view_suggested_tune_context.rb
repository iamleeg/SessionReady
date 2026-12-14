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

module Practising
  module Contexts
    # DCI Context for UC05 — View Suggested Tune.
    # Binds the Musician's Tunebook to PracticeCandidatePool and their SignIn to SuggestionHistory.
    class ViewSuggestedTuneContext
      # «useCaseRealization»: Errors escaping this context are counted against UC05 (UC18 R2).
      USE_CASE = "UC05"

      Result = Data.define(:status, :suggestion) do
        def success?
          status == :success
        end

        def empty_tunebook?
          status == :empty_tunebook
        end

        def tune
          suggestion&.tune
        end

        def self.success(suggestion:)
          new(status: :success, suggestion: suggestion)
        end

        def self.empty_tunebook
          new(status: :empty_tunebook, suggestion: nil)
        end
      end

      def initialize(sign_in_repository:, tunebook_repository:, suggestion_history_repository:, rng: Random.new, clock: -> { Time.now })
        @sign_in_repository = sign_in_repository
        @tunebook_repository = tunebook_repository
        @suggestion_history_repository = suggestion_history_repository
        @rng = rng
        @clock = clock
      end

      # Enforces UC05 OCL pre and postconditions:
      # - pre:  SignIn.allInstances()->notEmpty()
      # - post: tunebook.tunes->isEmpty() or Suggestion references a Tune in the Musician's Tunebook
      def call
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: SignIn.allInstances()->notEmpty() (Musician must be signed in)"
        end

        tunebook = @tunebook_repository.owned_by(current_sign_in.musician)
        return Result.empty_tunebook if tunebook.empty?

        history = Practising::Roles::SuggestionHistory.new(
          current_sign_in,
          history_repository: @suggestion_history_repository
        )
        pool = Practising::Roles::PracticeCandidatePool.new(
          tunebook,
          rng: @rng,
          now: @clock.call
        )

        selected_tune, reset_needed = pool.select_weighted_tune(excluding_ids: history.suggested_tune_ids)
        history.reset! if reset_needed
        history.record(selected_tune.id) unless selected_tune.id.nil?

        suggestion = Practising::Suggestion.new(sign_in: current_sign_in, tune: selected_tune, tunebook:)
        Result.success(suggestion: suggestion)
      end
    end
  end
end
