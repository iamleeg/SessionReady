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

module TheSession
  class CachedCatalogTest < ActiveSupport::TestCase
    setup do
      @cache_store = TheSession::LocalCacheStore.new
    end

    test "returns cached tune without calling the HTTP client on cache hit" do
      @cache_store.upsert_tune(
        tune_id: 10935,
        name: "The Banshee",
        tune_type: "reel",
        settings: [ { setting_id: 109351, key: "Gmaj", meter: "4/4", abc: "|:G2 GD:|" } ]
      )

      http_called = false
      fake_http = Class.new do
        define_method(:fetch_tune) { |_id| http_called = true; raise "Should not be called" }
      end.new

      catalog = TheSession::CachedCatalog.new(cache_store: @cache_store, http_client: fake_http)
      result = catalog.fetch_tune(10935)

      assert result.success?
      assert_not http_called
      assert_equal "The Banshee", result.tune_entry.name
      assert_equal 1, result.tune_entry.settings.size
    end

    test "fetches from HTTP on cache miss and backfills the local cache" do
      http_calls = 0
      fake_http = Class.new do
        define_method(:fetch_tune) do |tune_id|
          http_calls += 1
          entry = Music::Ports::TheSessionCatalog::TuneEntry.new(
            tune_id: tune_id,
            name: "The Kesh Jig",
            tune_type: "jig",
            settings: [
              Music::Ports::TheSessionCatalog::SettingEntry.new(
                setting_id: 501,
                key: "Gmaj",
                meter: "6/8",
                abc: "|:G3 GAB:|"
              )
            ]
          )
          Music::Ports::TheSessionCatalog::CatalogResult.success(tune_entry: entry)
        end
      end.new

      catalog = TheSession::CachedCatalog.new(cache_store: @cache_store, http_client: fake_http)

      first = catalog.fetch_tune(55)
      assert first.success?
      assert_equal 1, http_calls

      second = catalog.fetch_tune(55)
      assert second.success?
      assert_equal 1, http_calls, "Second lookup should hit local cache"
      assert_equal "The Kesh Jig", second.tune_entry.name
    end

    test "returns failure when cache misses and HTTP fetch fails" do
      failing_http = Class.new do
        def fetch_tune(_id)
          Music::Ports::TheSessionCatalog::CatalogResult.failure(
            error_code: :fetch_failed,
            error_message: "Not found"
          )
        end
      end.new

      catalog = TheSession::CachedCatalog.new(cache_store: @cache_store, http_client: failing_http)
      result = catalog.fetch_tune(999999)

      assert_not result.success?
      assert_equal :fetch_failed, result.error_code
    end
  end
end
