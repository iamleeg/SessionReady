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
  end
end
