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

class CredentialsController < ApplicationController
  # «useCaseStep»: the use-case step of each request, for Error Reports (UC18 R9).
  use_case_step "UC14", 1, only: :edit
  use_case_step "UC14", 3, only: :update

  def edit
  end

  def update
    result = container.update_credentials.call(
      current_credentials: params[:current_password],
      new_credentials: params[:new_password],
      new_credentials_confirmation: params[:new_password_confirmation]
    )

    if result.success?
      redirect_to tunebook_path, notice: "Credentials updated."
    else
      @error_message = result.error_message
      render :edit, status: :unprocessable_entity
    end
  end
end
