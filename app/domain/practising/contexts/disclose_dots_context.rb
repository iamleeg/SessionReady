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
    # DCI Context for UC08 — Disclose Dots.
    # Binds the Musician's SignIn to SuggestionHistory and the suggested Tune to NotatedTune.
    class DiscloseDotsContext
      # «useCaseRealization»: Errors escaping this context are counted against UC08 (UC18 R2).
      USE_CASE = "UC08"

      Result = Data.define(:status, :tune, :scope, :dots, :renderable_abc) do
        def success?
          status == :success
        end

        def self.success(tune:, scope:, dots:, renderable_abc:)
          new(status: :success, tune: tune, scope: scope, dots: dots, renderable_abc: renderable_abc)
        end
      end

      def initialize(sign_in_repository:, tunebook_repository:, suggestion_history_repository:)
        @sign_in_repository = sign_in_repository
        @tunebook_repository = tunebook_repository
        @suggestion_history_repository = suggestion_history_repository
      end

      # Enforces UC08 OCL preconditions:
      # - pre: Practising::Suggestion.allInstances()->exists(s | not s.tune.dots.oclIsUndefined() and s.tune.dots.size() > 0)
      def call(tune_id:, scope:)
        current_sign_in = @sign_in_repository.current
        unless current_sign_in.is_a?(Authentication::SignIn) && !current_sign_in.id.nil?
          raise ContractError, "Precondition violated: Musician must be signed in"
        end

        history = Practising::Roles::SuggestionHistory.new(
          current_sign_in,
          history_repository: @suggestion_history_repository
        )
        unless history.suggested_tune_ids.include?(tune_id)
          raise ContractError, "Precondition violated: Tune must be currently suggested in the active SignIn"
        end

        tune = @tunebook_repository.owned_by(current_sign_in.musician).tunes.find { |t| t.id == tune_id }
        unless tune
          raise ContractError, "Precondition violated: suggested Tune must belong to the Musician's Tunebook"
        end

        notated_tune = Practising::Roles::NotatedTune.new(tune)
        disclosed = notated_tune.disclose_dots(scope: scope)

        Result.success(
          tune: tune,
          scope: scope,
          dots: disclosed,
          renderable_abc: notated_tune.renderable_abc(disclosed)
        )
      end
    end
  end
end
