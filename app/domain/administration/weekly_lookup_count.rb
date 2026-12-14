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
  # One bar of the UC19 histogram.
  #   inv: self.hits >= 0 and self.misses >= 0 and (self.weekStart - 259200).mod(604800) = 0
  #   inv: hitProportion, as HitProportion
  WeeklyLookupCount = Data.define(:week_start, :hits, :misses) do
    include HitProportion

    def initialize(week_start:, hits:, misses:)
      super(week_start: week_start.utc, hits:, misses:)
      require_counts!("WeeklyLookupCount")
      require_week_start!("WeeklyLookupCount")
    end
  end
end
