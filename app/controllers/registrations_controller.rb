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

class RegistrationsController < ApplicationController
  # «useCaseStep»: the use-case step of each request, for Error Reports (UC18 R9).
  use_case_step "UC01", 1, only: :new
  use_case_step "UC01", 3, only: :create

  allow_signed_out

  def new
  end

  def create
    result = container.register_musician.call(
      username: params[:username],
      credentials: params[:password],
      credentials_confirmation: params[:password_confirmation]
    )

    if result.success?
      redirect_to tunebook_path
    else
      @username = params[:username]
      @error_message = result.error_message
      render :new, status: :unprocessable_entity
    end
  end
end
