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
  # How many lookups of Tunes from thesession.org were Cache Hits and Cache Misses in one week (UC19).
  #   inv: self.hits >= 0 and self.misses >= 0 and self.hits + self.misses >= 1 and
  #        (self.weekStart - 259200).mod(604800) = 0
  CacheLookupTally = Data.define(:week_start, :hits, :misses) do
    include HitProportion

    def initialize(week_start:, hits:, misses:)
      super(week_start: week_start.utc, hits:, misses:)
      require_counts!("CacheLookupTally")
      require_week_start!("CacheLookupTally")
      raise ContractError, "Invariant violated: CacheLookupTally.hits + CacheLookupTally.misses >= 1" if (hits + misses).zero?
    end
  end
end
