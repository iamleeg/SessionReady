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

# UC17 — View Musician Count. Like every page, it requires sign-in; a signed-in Musician who is not an
# Administrator gets the not-found page, so the Administration UI does not reveal that it exists.
class AdministrationsController < ApplicationController
  before_action :require_administrator

  def show
    @musician_count = container.view_musician_count.call.musician_count
  end

  private

  def require_administrator
    return if current_musician.administrator?

    render file: Rails.public_path.join("404.html"), status: :not_found, layout: false
  end
end
