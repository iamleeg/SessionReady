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

# UC19 — View thesession.org Cache Performance: the weekly histogram of lookups (step 2) and the totals
# (step 3), or the A1 message when there have been no lookups.
class CachePerformancesController < ApplicationController
  include RequiresAdministrator

  # «useCaseStep»: the use-case step of each request, for Error Reports (UC18 R9).
  use_case_step "UC19", 1, only: :show

  def show
    context = container.view_thesession_cache_performance
    @histogram = context.overview(now: Time.current)
    @totals = context.totals
    # A1: no lookups at all; the use case ends without totals.
    @no_lookups = @totals.hits.zero? && @totals.misses.zero?
  end
end
