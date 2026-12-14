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
  # Cache Hits and Cache Misses over every week (UC19 step 3).
  #   inv: self.hits >= 0 and self.misses >= 0
  #   inv: hitProportion, as HitProportion
  LookupTotals = Data.define(:hits, :misses) do
    include HitProportion

    def initialize(hits:, misses:)
      super
      require_counts!("LookupTotals")
    end
  end
end
