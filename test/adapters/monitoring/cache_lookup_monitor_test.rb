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
require "support/failure_injection"

module Monitoring
  # The CacheLookupMonitor's afterReturning advice (UC19), woven into the real cache store, and seen
  # through CachedCatalog, the only thing that looks Tunes up (R1).
  class CacheLookupMonitorTest < ActiveSupport::TestCase
    include FailureInjection

    NOW = Time.utc(2026, 12, 16, 12)
    SUNDAY = Time.utc(2026, 12, 13)

    class FakeHttpClient
      attr_reader :calls

      def initialize(result)
        @result = result
        @calls = 0
      end

      def fetch_tune(_tune_id)
        @calls += 1
        @result
      end
    end

    setup do
      travel_to NOW
      @store = Web::Container.the_session_cache_store
      @log = Web::Container.cache_lookup_log
      @store.upsert_tune(tune_id: 1, name: "The Kesh", tune_type: "jig",
        settings: [ { setting_id: 11, key: "Gmajor", meter: "6/8", abc: "|:G3 GAB:|" } ])
    end

    def counts = @log.tallies.map { |t| [ t.hits, t.misses ] }

    def catalog(result = Music::Ports::TheSessionCatalog::CatalogResult.failure(error_code: :fetch_failed, error_message: "down"))
      @http = FakeHttpClient.new(result)
      TheSession::CachedCatalog.new(cache_store: @store, http_client: @http)
    end

    test "the cache store is woven, once" do
      assert TheSession::LocalCacheStore.instance_variable_defined?(CacheLookupMonitor::WOVEN)
      assert_equal 1, TheSession::LocalCacheStore.ancestors.count { |m| m.inspect.start_with?("Monitoring::CacheLookupMonitor") }
    end

    test "a Tune found in the cache is a Cache Hit" do
      assert catalog.fetch_tune(1).success?

      assert_equal [ [ 1, 0 ] ], counts
      assert_equal SUNDAY, @log.tallies.first.week_start
    end

    test "a Tune not in the cache is a Cache Miss, even when thesession.org cannot be reached (R2)" do
      assert_not catalog.fetch_tune(2).success?

      assert_equal 1, @http.calls
      assert_equal [ [ 0, 1 ] ], counts
    end

    test "refreshing the cache is not a lookup (R4)" do
      @store.bulk_import_dump([ { tune_id: 3, setting_id: 31, name: "The Silver Spear", type: "reel", mode: "Dmajor", abc: "|:FA:|" } ])

      assert_empty @log.tallies
    end

    test "a lookup that raises is not counted, and the exception is unchanged" do
      store = TheSession::LocalCacheStore.new
      failing(TheSession::TheSessionTuneRecord, :find_by, IOError.new("cache unreadable")) do
        error = assert_raises(IOError) { store.find_tune(1) }
        assert_equal "cache unreadable", error.message
      end

      assert_empty @log.tallies
    end

    test "a lookup that cannot be counted still returns its Tune, and is only logged (R8)" do
      failing_log = Class.new(Administration::Ports::CacheLookupLog) { def record_lookup(**) = raise("log unwritable") }.new
      logged = StringIO.new
      store_class = Class.new(TheSession::LocalCacheStore)
      CacheLookupMonitor.weave(store_class, cache_lookup_log: -> { failing_log }, logger: -> { Logger.new(logged) })

      assert_equal "The Kesh", store_class.new.find_tune(1).name
      assert_includes logged.string, "log unwritable"
    end
  end
end
