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

module Monitoring
  # «aspect» CacheLookupMonitor (UC19). Pointcut cacheLookups: execution(* TheSession::LocalCacheStore.findTune(..)),
  # the one place SessionReady looks a Tune up in its local copy of thesession.org's data (R1). Fetching a
  # Musician's Tunebook list (R3) and refreshing the cache (R4) never call it, so they are never counted.
  #
  # Advice countLookup, afterReturning: a Tune found is a Cache Hit, and nil is a Cache Miss, counted
  # before any fetch from thesession.org, so whether or not that succeeds (R2). A lookup that raises is
  # not counted. Counting never changes the lookup's result (R8): a failure to count is only logged.
  #   post: the tally for weekStartOf(occurredAt) has one more hit if found, and one more miss if not
  #
  # LocalCacheStore knows nothing of this: config/initializers/cache_monitoring.rb weaves it as Zeitwerk
  # loads the class.
  module CacheLookupMonitor
    WOVEN = :@__session_ready_cache_lookup_monitor_woven

    module_function

    def weave(cache_store_class, cache_lookup_log: -> { Web::Container.cache_lookup_log },
              clock: -> { Time.current }, logger: -> { Rails.logger })
      return if cache_store_class.instance_variable_defined?(WOVEN)

      cache_store_class.prepend(advice_module(cache_lookup_log, clock, logger))
      cache_store_class.instance_variable_set(WOVEN, true)
    end

    def advice_module(cache_lookup_log, clock, logger)
      Module.new do
        define_method(:find_tune) do |*args, **kwargs, &block|
          super(*args, **kwargs, &block).tap do |found|
            outcome = found.nil? ? Administration::LookupOutcome::MISS : Administration::LookupOutcome::HIT
            cache_lookup_log.call.record_lookup(outcome:, occurred_at: clock.call)
          rescue StandardError => error
            logger.call.warn("UC19: could not count a thesession.org cache lookup: #{error.class}: #{error.message}")
          end
        end

        define_singleton_method(:inspect) { "Monitoring::CacheLookupMonitor::CountLookup(find_tune)" }
      end
    end
  end
end
