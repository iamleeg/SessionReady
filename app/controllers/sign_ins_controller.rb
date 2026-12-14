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
  # «useCaseStep»: the use-case step of each request, for Error Reports (UC18 R9).
  use_case_step "UC02", 1, only: :new
  use_case_step "UC02", 3, only: :create
  use_case_step "UC15", 1, only: :destroy

  allow_signed_out

  # UC02 R1: at most this many sign-in attempts from one source in any window; others are refused (A3).
  ATTEMPTS_PER_SOURCE = 10
  ATTEMPT_WINDOW = 3.minutes

  rate_limit to: ATTEMPTS_PER_SOURCE, within: ATTEMPT_WINDOW, only: :create,
    store: Web::Container.sign_in_attempt_store, with: :refuse_sign_in

  def new
  end

  def create
    result = container.log_in_musician.call(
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
      container.log_out_musician.call
    end

    redirect_to root_path
  end

  private

  def refuse_sign_in
    @username = params[:username]
    @error_message = "Sign-in is temporarily unavailable because there have been too many attempts. " \
      "Please try again later."
    render :new, status: :too_many_requests
  end
end
