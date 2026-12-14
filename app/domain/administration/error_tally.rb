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
  # How many Errors one origin had in one week (UC18), and when the latest of them happened.
  #   inv: self.count >= 1
  #   inv: (self.weekStart - 259200).mod(604800) = 0
  #   inv: self.lastOccurredAt >= self.weekStart and self.lastOccurredAt < self.weekStart + 604800
  ErrorTally = Data.define(:origin, :week_start, :count, :last_occurred_at) do
    def initialize(origin:, week_start:, count:, last_occurred_at:)
      week_start = week_start.utc
      last_occurred_at = last_occurred_at.utc
      raise ContractError, "ErrorTally.origin must be an ErrorOrigin" unless ErrorOrigin.valid?(origin)
      raise ContractError, "Invariant violated: ErrorTally.count >= 1" unless count.is_a?(Integer) && count >= 1
      unless Week.start_of(week_start) == week_start
        raise ContractError, "Invariant violated: ErrorTally.weekStart is the start of a week"
      end
      unless last_occurred_at >= week_start && last_occurred_at < week_start + Week::LENGTH
        raise ContractError, "Invariant violated: ErrorTally.lastOccurredAt is within its week"
      end

      super
    end
  end
end
