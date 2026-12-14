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
  # The Errors in one use case (or Unattributed) in the UC18 list.
  #   inv: self.errorCount >= 0 and (self.errorCount = 0 implies self.lastOccurredAt.oclIsUndefined())
  #        and (self.errorCount > 0 implies not self.lastOccurredAt.oclIsUndefined())
  UseCaseErrorSummary = Data.define(:origin, :error_count, :last_occurred_at) do
    def initialize(origin:, error_count:, last_occurred_at:)
      raise ContractError, "UseCaseErrorSummary.origin must be an ErrorOrigin" unless ErrorOrigin.valid?(origin)
      unless error_count.is_a?(Integer) && error_count >= 0
        raise ContractError, "Invariant violated: UseCaseErrorSummary.errorCount >= 0"
      end
      unless last_occurred_at.nil? == error_count.zero?
        raise ContractError,
          "Invariant violated: UseCaseErrorSummary.lastOccurredAt is defined exactly when errorCount > 0"
      end

      super
    end
  end
end
