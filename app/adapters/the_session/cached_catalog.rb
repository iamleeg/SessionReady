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

module TheSession
  # Driven adapter implementing Music::Ports::TheSessionCatalog.
  # Checks the local SQLite cache first; falls back to thesession.org HTTP JSON API
  # on cache miss and backfills the cache.
  class CachedCatalog < Music::Ports::TheSessionCatalog
    def initialize(cache_store:, http_client:)
      @cache_store = cache_store
      @http_client = http_client
    end

    def fetch_tune(tune_id)
      cached = @cache_store.find_tune(tune_id)
      return CatalogResult.success(tune_entry: cached) if cached

      result = @http_client.fetch_tune(tune_id)
      if result.success?
        entry = result.tune_entry
        @cache_store.upsert_tune(
          tune_id: entry.tune_id,
          name: entry.name,
          tune_type: entry.tune_type,
          settings: entry.settings.map { |s| { setting_id: s.setting_id, key: s.key, meter: s.meter, abc: s.abc } }
        )
      end

      result
    end

    def fetch_member_tunebook(member_id)
      @http_client.fetch_member_tunebook(member_id)
    end

    # «useCaseStep»: each operation is an exchange with thesession.org, at one use-case step (UC18 R9).
    extend Monitoring::UseCaseSteps::Operations
    use_case_step "UC13", 3, on: :fetch_tune
    use_case_step "UC04", 4, on: :fetch_member_tunebook
  end
end
