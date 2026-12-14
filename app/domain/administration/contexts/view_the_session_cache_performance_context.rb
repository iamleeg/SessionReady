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
  module Contexts
    # DCI Context for UC19 — View thesession.org Cache Performance. Both operations are queries (R7:
    # looking changes nothing), and each has the same precondition: the signed-in Musician is an
    # Administrator.
    class ViewTheSessionCachePerformanceContext
      # «useCaseRealization»: Errors escaping this context are counted against UC19 (UC18 R2).
      USE_CASE = "UC19"

      include SignedInAdministrator

      def initialize(sign_in_repository:, cache_lookup_log:)
        @sign_in_repository = sign_in_repository
        @cache_lookup_log = cache_lookup_log
      end

      # Step 2.
      #   post: result = self.cacheLookupLog.weeklyHistogram(now)
      def overview(now:)
        signed_in_administrator
        @cache_lookup_log.weekly_histogram(now:)
      end

      # Step 3.
      #   post: result = self.cacheLookupLog.totals()
      def totals
        signed_in_administrator
        @cache_lookup_log.totals
      end
    end
  end
end
