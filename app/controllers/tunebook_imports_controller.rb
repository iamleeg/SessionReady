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

class TunebookImportsController < ApplicationController
  # «useCaseStep»: the use-case step of each request, for Error Reports (UC18 R9).
  use_case_step "UC04", 1, only: :new
  use_case_step("UC04", only: :create) { params[:confirm_member_id].present? ? 5 : 3 }

  def new
  end

  def create
    if params[:confirm_member_id].present?
      member_id = Integer(params[:confirm_member_id], 10)
      tune_ids = Array(params[:tune_ids]).map(&:to_i).select { |id| id > 0 }.uniq

      ImportTunebookFromTheSessionJob.perform_later(
        musician_id: current_musician.id,
        member_id: member_id,
        tune_ids: tune_ids.presence
      )

      count_text = tune_ids.any? ? "#{tune_ids.size} #{'tune'.pluralize(tune_ids.size)}" : "tunes"
      redirect_to tunebook_path,
                  notice: "Importing #{count_text} from thesession.org tunebook ##{member_id} in the background. Refresh shortly to see your Tunes."
    else
      @source = params[:source].to_s
      result = container.import_tunebook_from_the_session.preview(source: @source)
      if result.success?
        @member_id = result.member_id
        @tune_ids = result.tune_ids
        @tune_count = result.tune_ids.size
        render :new
      else
        @error_message = result.error_message
        render :new, status: :unprocessable_entity
      end
    end
  rescue ArgumentError
    redirect_to new_tunebook_import_path
  end
end
