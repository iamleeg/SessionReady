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

# UC18 — View Error Reports: the weekly histogram and the Errors in each use case (steps 1–3), and the
# recent Error Reports of the chosen use case (steps 4–5).
class ErrorOverviewsController < ApplicationController
  include RequiresAdministrator
  include ErrorReportsHelper

  # «useCaseStep»: the use-case step of each request, for Error Reports (UC18 R9).
  use_case_step "UC18", 1, only: :index
  use_case_step "UC18", 4, only: :show

  def index
    context = container.view_error_reports
    @histogram = context.overview(now: Time.current)
    @summaries = context.use_case_summaries
    @no_errors = @summaries.all? { |summary| summary.error_count.zero? }
  end

  def show
    @origin = origin_from_param(params[:id])
    return render_not_found unless @origin

    @reports = container.view_error_reports.recent_reports(origin: @origin, now: Time.current)
    # A2: no recent Errors in the chosen use case; the flow resumes at step 2.
    redirect_to administration_errors_path, notice: "There are no Error Reports for this use case." if @reports.empty?
  end
end
