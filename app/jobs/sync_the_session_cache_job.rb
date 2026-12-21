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

require "net/http"
require "uri"

# Weekly job streaming the adactio/TheSession-data tunes.json dump to populate the local cache.
class SyncTheSessionCacheJob < ApplicationJob
  queue_as :default

  DUMP_URL = "https://github.com/adactio/TheSession-data/raw/main/json/tunes.json"
  MAX_REDIRECTS = 5
  OPEN_TIMEOUT = 10
  READ_TIMEOUT = 120
  IO_CHUNK_SIZE = 16_384

  def perform(dump_url: DUMP_URL, cache_store: Web::Container.the_session_cache_store, fetcher: nil)
    rows = Enumerator.new do |yielder|
      parser = TheSession::JsonArrayStreamParser.new { |row| yielder << row }
      stream_dump(dump_url, fetcher) { |chunk| parser << chunk }
      parser.finish
    end

    cache_store.bulk_import_dump(rows)
  end

  private

  def stream_dump(url, fetcher, &on_chunk)
    if fetcher
      source = fetcher.call(url)
      if source.respond_to?(:read)
        while (chunk = source.read(IO_CHUNK_SIZE))
          on_chunk.call(chunk)
        end
      else
        on_chunk.call(source.to_s)
      end
    else
      fetch_dump_stream(url, &on_chunk)
    end
  end

  def fetch_dump_stream(url, redirects_remaining = MAX_REDIRECTS, &on_chunk)
    uri = URI.parse(url)
    redirect_url = nil

    Net::HTTP.start(
      uri.host,
      uri.port,
      use_ssl: uri.scheme == "https",
      open_timeout: OPEN_TIMEOUT,
      read_timeout: READ_TIMEOUT
    ) do |http|
      request = Net::HTTP::Get.new(uri.request_uri)
      request["User-Agent"] = TheSession::HttpClient::USER_AGENT

      http.request(request) do |response|
        if response.is_a?(Net::HTTPRedirection)
          raise "Too many redirects downloading TheSession-data dump" if redirects_remaining <= 0

          location = response["location"]
          raise "Redirect missing Location header downloading TheSession-data dump" if location.nil? || location.empty?

          next_uri = URI.join(uri, location)
          raise "Refusing non-HTTPS redirect to #{next_uri.scheme}" unless next_uri.scheme == "https"

          redirect_url = next_uri.to_s
        elsif response.is_a?(Net::HTTPSuccess)
          response.read_body(&on_chunk)
        else
          raise "Failed to download TheSession-data dump: HTTP #{response.code}"
        end
      end
    end

    fetch_dump_stream(redirect_url, redirects_remaining - 1, &on_chunk) if redirect_url
  end
end
