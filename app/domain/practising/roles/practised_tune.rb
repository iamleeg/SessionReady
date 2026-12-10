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

require "delegate"

module Practising
  module Roles
    # DCI Role played by Music::Tune during UC06 (Record Practice).
    # Enforces OCL pre/postconditions on PractisedTune::recordPractice:
    # - pre:  confidence.oclIsUndefined() or (confidence >= 1 and confidence <= 3)
    # - post: result.lastPractised = practisedAt and (confidence.oclIsUndefined() or result.confidence = confidence)
    class PractisedTune < SimpleDelegator
      def initialize(tune, tunebook_id:, tunebook_repository:)
        super(tune)
        @tunebook_id = tunebook_id
        @tunebook_repository = tunebook_repository
      end

      def record_practice(practised_at:, confidence: nil)
        unless practised_at.is_a?(String) && !practised_at.strip.empty?
          raise ContractError, "Precondition violated: practisedAt must be a non-empty timestamp"
        end

        unless confidence.nil? || (confidence.is_a?(Integer) && confidence >= 1 && confidence <= 3)
          raise ContractError, "Precondition violated: confidence.oclIsUndefined() or (confidence >= 1 and confidence <= 3)"
        end

        effective_confidence = confidence.nil? ? self.confidence : confidence
        updated = @tunebook_repository.record_practice(
          @tunebook_id,
          id,
          last_practised: practised_at,
          confidence: effective_confidence
        )

        unless updated.is_a?(Music::Tune) &&
               updated.last_practised == practised_at &&
               updated.confidence == effective_confidence
          raise ContractError, "Postcondition violated: result.lastPractised = practisedAt and confidence updated appropriately"
        end

        updated
      end
    end
  end
end
