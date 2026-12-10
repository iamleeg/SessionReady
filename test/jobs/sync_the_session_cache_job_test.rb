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

class SyncTheSessionCacheJobTest < ActiveSupport::TestCase
  test "imports weekly TheSession-data tunes.json dump idempotently into local cache" do
    sample_dump = [
      {
        "tune_id" => "1",
        "setting_id" => "101",
        "name" => "Cooley's",
        "type" => "reel",
        "meter" => "4/4",
        "mode" => "Edorian",
        "abc" => "|:EBBA B2 EB:|"
      },
      {
        "tune_id" => "1",
        "setting_id" => "102",
        "name" => "Cooley's",
        "type" => "reel",
        "meter" => "4/4",
        "mode" => "Gmajor",
        "abc" => "|:G2 GD EDEG:|"
      }
    ].to_json

    cache_store = TheSession::LocalCacheStore.new
    fetcher = ->(_url) { sample_dump }

    counts = SyncTheSessionCacheJob.perform_now(cache_store: cache_store, fetcher: fetcher)
    assert_equal({ tunes: 1, settings: 2 }, counts)

    # Re-running is idempotent
    SyncTheSessionCacheJob.perform_now(cache_store: cache_store, fetcher: fetcher)

    cached = cache_store.find_tune(1)
    assert_not_nil cached
    assert_equal "Cooley's", cached.name
    assert_equal "reel", cached.tune_type
    assert_equal [ 101, 102 ], cached.settings.map(&:setting_id)
  end
end
