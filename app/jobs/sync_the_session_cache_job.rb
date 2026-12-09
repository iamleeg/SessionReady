require "net/http"
require "json"
require "uri"

# Weekly job fetching the adactio/TheSession-data tunes.json dump to populate the local cache.
class SyncTheSessionCacheJob < ApplicationJob
  queue_as :default

  DUMP_URL = "https://raw.githubusercontent.com/adactio/TheSession-data/main/json/tunes.json"

  def perform(dump_url: DUMP_URL, cache_store: Web::Container.the_session_cache_store, fetcher: nil)
    raw_json = fetcher ? fetcher.call(dump_url) : fetch_dump(dump_url)
    rows = JSON.parse(raw_json)
    raise ArgumentError, "Expected JSON array from TheSession-data dump" unless rows.is_a?(Array)

    cache_store.bulk_import_dump(rows)
  end

  private

  def fetch_dump(url)
    uri = URI.parse(url)
    response = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https", open_timeout: 10, read_timeout: 60) do |http|
      request = Net::HTTP::Get.new(uri.request_uri)
      request["User-Agent"] = TheSession::HttpClient::USER_AGENT
      http.request(request)
    end

    raise "Failed to download TheSession-data dump: HTTP #{response.code}" unless response.is_a?(Net::HTTPSuccess)

    response.body
  end
end
