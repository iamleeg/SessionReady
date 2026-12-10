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

class ProfilesAndDotsControllerTest < ActionDispatch::IntegrationTest
  def sign_up_with_notated_tune(username:)
    post registrations_path, params: {
      username: username,
      password: "secret123",
      password_confirmation: "secret123"
    }
    musician = Web::Container.musician_repository.find_by_username(username)
    tune = Web::Container.tunebook_repository.add_tune(
      musician.tunebook.id,
      Music::Tune.new(
        title: "The Kesh Jig",
        key_tonic: "G",
        key_mode: "major",
        beats_per_bar: 6,
        beat_unit: 8,
        dots: "G3 GAB|ABA ABd|edd gdd|edB dBA|G3 GAB|ABA ABd|edd gdB|AGF G3|"
      )
    )
    [ musician, tune ]
  end

  test "Profile view houses UC12/UC14/UC15 controls and toggles sheet_music vs abc preference" do
    sign_up_with_notated_tune(username: "profiler")

    get profile_path
    assert_response :success
    assert_select "a", text: "Update Credentials"
    assert_select "button", text: "Log Out"
    assert_select "a", text: "Delete Account"
    assert_select "input[name='dots_display_mode'][value='sheet_music'][checked]"

    patch profile_path, params: { dots_display_mode: "abc" }
    assert_redirected_to profile_path

    follow_redirect!
    assert_select "input[name='dots_display_mode'][value='abc'][checked]"
  end

  test "cycles Dots Hidden -> FourBars -> FullScore -> Hidden with 'd' shortcut and honours display mode" do
    _musician, tune = sign_up_with_notated_tune(username: "cycler")

    get suggestion_path
    assert_response :success
    assert_select "a[data-shortcut='d'][aria-keyshortcuts='d']", text: "Show Dots"
    assert_select "[data-testid='disclosed-dots']", count: 0

    # Hidden -> FourBars (default sheet_music mode renders abc-renderer)
    get dots_path(tune_id: tune.id, scope: "preview")
    assert_response :success
    assert_select "[data-controller='abc-renderer'][data-testid='sheet-music-score']"
    assert_select "[data-testid='disclosed-dots']", text: "G3 GAB|ABA ABd|edd gdd|edB dBA|"
    assert_select "a[data-shortcut='d'][aria-keyshortcuts='d']", text: "Show the Rest"

    # FourBars -> FullScore
    get dots_path(tune_id: tune.id, scope: "full")
    assert_response :success
    assert_select "[data-testid='disclosed-dots']", text: "G3 GAB|ABA ABd|edd gdd|edB dBA|G3 GAB|ABA ABd|edd gdB|AGF G3|"
    assert_select "a[data-shortcut='d'][aria-keyshortcuts='d']", text: "Hide Dots"

    # FullScore -> Hidden (same Tune, no Dots)
    get dots_path(tune_id: tune.id, scope: "hidden")
    assert_response :success
    assert_select "[data-testid='suggested-tune-title']", text: "The Kesh Jig"
    assert_select "[data-testid='disclosed-dots']", count: 0
    assert_select "a[data-shortcut='d'][aria-keyshortcuts='d']", text: "Show Dots"

    # Switch to ABC-only preference in Profile
    patch profile_path, params: { dots_display_mode: "abc" }
    get dots_path(tune_id: tune.id, scope: "preview")
    assert_response :success
    assert_select "[data-testid='sheet-music-score']", count: 0
    assert_select "pre[data-testid='disclosed-dots']", text: "G3 GAB|ABA ABd|edd gdd|edB dBA|"
  end
end
