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

# UC18 — View Error Reports: one full Error Report (steps 6–7).
class ErrorReportsController < ApplicationController
  include RequiresAdministrator

  # «useCaseStep»: the use-case step of each request, for Error Reports (UC18 R9).
  use_case_step "UC18", 6, only: :show

  def show
    number = Integer(params[:id], 10, exception: false)
    @report = number && container.view_error_reports.report(number:)
    render_not_found unless @report
  end
end
