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
    # DCI Context for UC07 — Skip Suggested Tune.
    # Validates UC07 preconditions without recording practice on the skipped Tune;
    # the skipped Tune remains in SuggestionHistory so UC05 selects a different Tune.
    class SkipSuggestedTuneContext
      # «useCaseRealization»: Errors escaping this context are counted against UC07 (UC18 R2).
      USE_CASE = "UC07"

      Result = Data.define(:status, :skipped_tune) do
        def success?
          status == :success
        end

        def self.success(skipped_tune:)
          new(status: :success, skipped_tune: skipped_tune)
        end
      end

      def initialize(sign_in_repository:, tunebook_repository:, suggestion_history_repository:)
        @sign_in_repository = sign_in_repository
        @tunebook_repository = tunebook_repository
        @suggestion_history_repository = suggestion_history_repository
      end

      # Enforces UC07 OCL preconditions:
      # - pre: Practising::Suggestion.allInstances()->notEmpty()
      #        and Music::Tunebook.allInstances()->any(t | t.owner = s.signIn.musician).tunes->size() > 1
      def call(tune_id:)
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: Musician must be signed in"
        end

        tunebook = @tunebook_repository.owned_by(current_sign_in.musician)
        unless tunebook.tunes.size > 1
          raise ContractError, "Precondition violated: Tunebook must contain more than one Tune to skip"
        end

        history = Practising::Roles::SuggestionHistory.new(
          current_sign_in,
          history_repository: @suggestion_history_repository
        )
        unless history.suggested_tune_ids.include?(tune_id)
          raise ContractError, "Precondition violated: Practising::Suggestion.allInstances()->notEmpty() (Tune must be currently suggested)"
        end

        skipped_tune = tunebook.tunes.find { |t| t.id == tune_id }
        unless skipped_tune
          raise ContractError, "Precondition violated: skipped Tune must belong to the Musician's Tunebook"
        end

        Result.success(skipped_tune: skipped_tune)
      end
    end
  end
end
