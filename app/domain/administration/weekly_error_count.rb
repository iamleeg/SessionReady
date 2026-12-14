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
  # One bar of the UC18 histogram.
  #   inv: self.errorCount >= 0 and (self.weekStart - 259200).mod(604800) = 0
  WeeklyErrorCount = Data.define(:week_start, :error_count) do
    def initialize(week_start:, error_count:)
      week_start = week_start.utc
      unless error_count.is_a?(Integer) && error_count >= 0
        raise ContractError, "Invariant violated: WeeklyErrorCount.errorCount >= 0"
      end
      unless Week.start_of(week_start) == week_start
        raise ContractError, "Invariant violated: WeeklyErrorCount.weekStart is the start of a week"
      end

      super
    end
  end
end
