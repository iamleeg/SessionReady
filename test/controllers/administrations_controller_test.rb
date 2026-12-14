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

require "test_helper"
require "support/test_id_assertions"

# UC17 — View Musician Count, through the web: only an Administrator can see it.
class AdministrationsControllerTest < ActionDispatch::IntegrationTest
  include TestIdAssertions

  setup do
    sign_up("fiddler")
    delete sign_in_path
    sign_up("piper")
    delete sign_in_path
  end

  test "shows a signed-in Administrator the number of registered Musicians, counting the Administrator" do
    sign_in_as_administrator

    get administration_path

    assert_response :success
    assert_test_id "registered-musician-count", text: "3"
  end

  test "shows no individual Musician's details" do
    sign_in_as_administrator

    get administration_path

    assert_no_match(/fiddler|piper/, response.body)
  end

  test "offers the Administration UI in the navigation only to an Administrator" do
    post sign_in_path, params: { username: "fiddler", password: "secret123" }
    get profile_path
    assert_select "nav a", text: "Administration", count: 0

    delete sign_in_path
    sign_in_as_administrator
    get profile_path
    assert_select "nav a[href=?]", administration_path, text: "Administration"
  end

  test "shows a Musician who is not an Administrator the not-found page" do
    post sign_in_path, params: { username: "fiddler", password: "secret123" }

    get administration_path

    assert_response :not_found
    assert_no_test_id "registered-musician-count"
  end

  test "sends a signed-out visitor to sign in, like every other page" do
    get administration_path

    assert_redirected_to root_path
  end

  private

  def sign_up(username)
    post registrations_path, params: { username: username, password: "secret123", password_confirmation: "secret123" }
  end

  # Becoming an Administrator happens outside SessionReady, so the test sets the flag in the store directly.
  def sign_in_as_administrator
    sign_up("admin")
    delete sign_in_path
    Persistence::MusicianRecord.find_by!(username: "admin").update!(administrator: true)
    post sign_in_path, params: { username: "admin", password: "secret123" }
  end
end
