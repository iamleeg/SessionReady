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
    # DCI Context for UC06 — Record Practice.
    # Binds the Musician's SignIn to SuggestionHistory and the suggested Tune to PractisedTune.
    class RecordPracticeContext
      # «useCaseRealization»: Errors escaping this context are counted against UC06 (UC18 R2).
      USE_CASE = "UC06"

      Result = Data.define(:status, :tune) do
        def success?
          status == :success
        end

        def self.success(tune:)
          new(status: :success, tune: tune)
        end
      end

      def initialize(sign_in_repository:, tunebook_repository:, suggestion_history_repository:, clock: -> { Time.now })
        @sign_in_repository = sign_in_repository
        @tunebook_repository = tunebook_repository
        @suggestion_history_repository = suggestion_history_repository
        @clock = clock
      end

      # Enforces UC06 OCL precondition:
      # - pre: Practising::Suggestion.allInstances()->notEmpty()
      #        (Musician is signed in and the Tune was suggested in the current SignIn)
      def call(tune_id:, confidence: nil)
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: Musician must be signed in"
        end

        history = Practising::Roles::SuggestionHistory.new(
          current_sign_in,
          history_repository: @suggestion_history_repository
        )
        unless history.suggested_tune_ids.include?(tune_id)
          raise ContractError, "Precondition violated: Practising::Suggestion.allInstances()->notEmpty() (Tune must be currently suggested)"
        end

        tunebook = @tunebook_repository.owned_by(current_sign_in.musician)
        tune = tunebook.tunes.find { |t| t.id == tune_id }
        unless tune
          raise ContractError, "Precondition violated: suggested Tune must belong to the Musician's Tunebook"
        end

        practised_tune = Practising::Roles::PractisedTune.new(
          tune,
          tunebook_id: tunebook.id,
          tunebook_repository: @tunebook_repository
        )

        practised_at = @clock.call.utc.iso8601
        updated_tune = practised_tune.record_practice(practised_at: practised_at, confidence: confidence)
        Result.success(tune: updated_tune)
      end
    end
  end
end
