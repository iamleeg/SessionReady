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
  # The derived hitProportion of WeeklyLookupCount and LookupTotals (UC19):
  #   if self.hits + self.misses = 0 then self.hitProportion.oclIsUndefined()
  #   else self.hitProportion = self.hits / (self.hits + self.misses) endif
  # A Rational, so that it is exact; nil when there were no lookups.
  module HitProportion
    def hit_proportion
      lookups = hits + misses
      lookups.zero? ? nil : Rational(hits, lookups)
    end

    private

    def require_counts!(type)
      return if [ hits, misses ].all? { |n| n.is_a?(Integer) && n >= 0 }

      raise ContractError, "Invariant violated: #{type}.hits >= 0 and #{type}.misses >= 0"
    end

    def require_week_start!(type)
      return if Week.start_of(week_start) == week_start

      raise ContractError, "Invariant violated: #{type}.weekStart is the start of a week"
    end
  end
end
