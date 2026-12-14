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

module Administration
  # The detailed record of one Error (UC18). number is assigned when the ErrorLog records it.
  #   inv: self.summary.size() > 0
  #   inv: self.step.oclIsUndefined() = (self.origin = ErrorOrigin::unattributed)
  # The credentials invariant (R7) is upheld by whoever writes the text: see Monitoring::UnhandledErrorRecorder.
  ErrorReport = Data.define(:number, :origin, :step, :occurred_at, :summary, :description, :technical_detail) do
    def initialize(number:, origin:, step:, occurred_at:, summary:, description:, technical_detail:)
      unless ErrorOrigin.valid?(origin)
        raise ContractError, "ErrorReport.origin must be an ErrorOrigin (got #{origin.inspect})"
      end
      unless step.nil? || step.is_a?(UseCaseStep)
        raise ContractError, "ErrorReport.step must be a UseCaseStep or undefined"
      end
      unless step.nil? == (origin == ErrorOrigin::UNATTRIBUTED)
        raise ContractError,
          "Invariant violated: ErrorReport.step.oclIsUndefined() = (ErrorReport.origin = ErrorOrigin::unattributed)"
      end
      unless summary.is_a?(String) && !summary.empty?
        raise ContractError, "Invariant violated: ErrorReport.summary.size() > 0"
      end

      super(number:, origin:, step:, occurred_at:, summary:,
        description: description.to_s, technical_detail: technical_detail.to_s)
    end
  end
end
