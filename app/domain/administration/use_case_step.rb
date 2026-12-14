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
  # A step of a use case's basic flow at which the system can tell where it is: a Musician's request,
  # the start of background work, or an exchange with thesession.org (UC18 R9).
  #   inv: self.number >= 1 and self.useCase <> ErrorOrigin::unattributed
  UseCaseStep = Data.define(:use_case, :number) do
    def initialize(use_case:, number:)
      unless ErrorOrigin.valid?(use_case) && use_case != ErrorOrigin::UNATTRIBUTED
        raise ContractError, "Invariant violated: UseCaseStep.useCase <> ErrorOrigin::unattributed (got #{use_case.inspect})"
      end
      unless number.is_a?(Integer) && number >= 1
        raise ContractError, "Invariant violated: UseCaseStep.number >= 1 (got #{number.inspect})"
      end

      super
    end

    def to_s
      "#{ErrorOrigin.use_case(use_case)} step #{number}"
    end
  end
end
