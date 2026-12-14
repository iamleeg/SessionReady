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

# UC02 step 4 and A2: where a Musician starts after signing in, decided in the web layer because it
# depends on both Authentication (the SignIn) and Music (the Musician's own Tunebook).
class SignInLandingTest < ActionDispatch::IntegrationTest
  setup do
    post registrations_path, params: { username: "fiddler", password: "secret123", password_confirmation: "secret123" }
    delete sign_in_path
  end

  test "a Musician with an empty Tunebook starts at their Tunebook (A2)" do
    post sign_in_path, params: { username: "fiddler", password: "secret123" }
    assert_redirected_to tunebook_path

    get root_path
    assert_redirected_to tunebook_path
  end

  test "a Musician with Tunes starts at a Suggested Tune (basic flow)" do
    musician = Persistence::MusicianRecord.find_by!(username: "fiddler")
    Persistence::TunebookRecord.find_by!(musician_id: musician.id).tunes.create!(title: "The Kesh Jig")

    post sign_in_path, params: { username: "fiddler", password: "secret123" }
    assert_redirected_to suggestion_path

    get root_path
    assert_redirected_to suggestion_path
  end

  test "registering gives the new Musician their own empty Tunebook (UC01)" do
    musician = Persistence::MusicianRecord.find_by!(username: "fiddler")

    assert_equal 0, Persistence::TunebookRecord.find_by!(musician_id: musician.id).tunes.count
  end
end
