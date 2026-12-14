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

class TunesControllerTest < ActionDispatch::IntegrationTest
  include TestIdAssertions

  setup do
    Web::Container.the_session_cache_store.upsert_tune(
      tune_id: 1,
      name: "Cooley's",
      tune_type: "reel",
      settings: [
        { setting_id: 11, key: "Edor", meter: "4/4", abc: "|:EBBA B2 EB|B2 AB dBAG:|" },
        { setting_id: 12, key: "Gmaj", meter: "4/4", abc: "|:G2 GD EDEG|AGAB d2 Bd:|" }
      ]
    )
  end

  def sign_up(username:)
    post registrations_path, params: {
      username: username,
      password: "secret123",
      password_confirmation: "secret123"
    }
  end

  test "UC13 A3 renders multiple settings as engraved Dots by default" do
    sign_up(username: "dots_importer")

    post tunes_path, params: { source: "thesession", thesession_url: "https://thesession.org/tunes/1" }
    assert_response :success
    assert_select "fieldset", 2
    assert_select "fieldset [data-testid='sheet-music-score'][data-controller='abc-renderer']", 2
    assert_select "fieldset [data-abc-renderer-abc-value*='K:Edor']", 1
    assert_select "fieldset [data-abc-renderer-abc-value*='K:Gmaj']", 1
  end

  test "UC13 A3 renders multiple settings as raw ABC Notation when Musician prefers abc" do
    sign_up(username: "abc_importer")
    patch profile_path, params: { dots_display_mode: "abc" }

    post tunes_path, params: { source: "thesession", thesession_url: "https://thesession.org/tunes/1" }
    assert_response :success
    assert_select "fieldset", 2
    assert_no_test_id "sheet-music-score"
    assert_select "[data-controller='abc-renderer']", 0
    assert_select "fieldset pre", 2
  end
end
