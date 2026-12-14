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

class ProfilesController < ApplicationController
  # «useCaseStep»: the use-case step of each request, for Error Reports (UC18 R9).
  # update changes the dots display preference, which no use case describes, so its Errors are Unattributed.
  use_case_step "UC16", 1, only: :show

  def show
    @musician = current_musician
  end

  def update
    container.update_profile_preferences.call(
      dots_display_mode: params[:dots_display_mode].to_s
    )

    redirect_to profile_path, notice: "Profile preferences updated."
  rescue Authentication::ContractError
    redirect_to profile_path
  end
end
