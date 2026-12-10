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

module Music
  class TheSessionUrlTest < ActiveSupport::TestCase
    test "parses valid thesession.org tune URLs and produces canonical JSON URL" do
      url = Music::TheSessionUrl.parse("https://thesession.org/tunes/10935")
      assert_not_nil url
      assert_equal 10935, url.tune_id
      assert_nil url.setting_id
      assert_equal "https://thesession.org/tunes/10935?format=json", url.canonical_json_url

      with_setting = Music::TheSessionUrl.parse("https://www.thesession.org/tunes/1/#setting2345")
      assert_equal 1, with_setting.tune_id
      assert_equal 2345, with_setting.setting_id
    end

    test "rejects non-thesession.org hosts, SSRF lookalikes, userinfo, and invalid paths" do
      [
        "https://example.com/tunes/10935",
        "https://thesession.org.evil.com/tunes/10935",
        "https://user@thesession.org/tunes/10935",
        "https://thesession.org/tunes/abc",
        "https://thesession.org/tunes/0",
        "https://thesession.org/discussions/10935",
        "ftp://thesession.org/tunes/10935",
        "",
        nil
      ].each do |bad|
        assert_nil Music::TheSessionUrl.parse(bad), "Expected nil for #{bad.inspect}"
      end
    end
  end
end
