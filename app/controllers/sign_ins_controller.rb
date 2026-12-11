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

class SignInsController < ApplicationController
  allow_signed_out

  def new
  end

  def create
    result = Web::Container.log_in_musician(session: session).call(
      username: params[:username],
      credentials: params[:password]
    )

    if result.success?
      if result.next_action == :show_suggestion
        redirect_to suggestion_path
      else
        redirect_to tunebook_path
      end
    else
      @username = params[:username]
      @error_message = result.error_message
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    if current_sign_in
      Web::Container.log_out_musician(session: session).call
    end

    redirect_to root_path
  end
end
