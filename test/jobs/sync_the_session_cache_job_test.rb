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
require "stringio"

class SyncTheSessionCacheJobTest < ActiveSupport::TestCase
  test "uses GitHub raw URL that resolves Git LFS objects" do
    assert_equal "https://github.com/adactio/TheSession-data/raw/main/json/tunes.json", SyncTheSessionCacheJob::DUMP_URL
  end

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

  test "streams IO dump and flushes in bounded batches" do
    rows = (1..5).map do |i|
      {
        "tune_id" => ((i + 1) / 2).to_s,
        "setting_id" => (200 + i).to_s,
        "name" => "Tune #{(i + 1) / 2}",
        "type" => "jig",
        "meter" => "6/8",
        "mode" => "Dmajor",
        "abc" => "|:DEF G2A:|"
      }
    end
    io = StringIO.new(rows.to_json)

    cache_store = TheSession::LocalCacheStore.new
    counts = cache_store.bulk_import_dump(
      Enumerator.new do |yielder|
        parser = TheSession::JsonArrayStreamParser.new { |row| yielder << row }
        while (chunk = io.read(13))
          parser << chunk
        end
        parser.finish
      end,
      batch_size: 2
    )

    assert_equal({ tunes: 3, settings: 5 }, counts)
    assert_equal [ 201, 202 ], cache_store.find_tune(1).settings.map(&:setting_id)
    assert_equal [ 205 ], cache_store.find_tune(3).settings.map(&:setting_id)
  end

  test "follows chained HTTPS redirects and streams response chunks" do
    sample_dump = [
      {
        "tune_id" => "7",
        "setting_id" => "701",
        "name" => "The Kesh",
        "type" => "jig",
        "meter" => "6/8",
        "mode" => "Gmajor",
        "abc" => "|:G3 GAB:|"
      }
    ].to_json

    requested_urls = []
    responses = {
      "https://github.com/adactio/TheSession-data/raw/main/json/tunes.json" =>
        fake_redirect("https://media.githubusercontent.com/media/adactio/TheSession-data/main/json/tunes.json"),
      "https://media.githubusercontent.com/media/adactio/TheSession-data/main/json/tunes.json" =>
        fake_redirect("https://objects.githubusercontent.com/lfs/tunes.json?token=abc"),
      "https://objects.githubusercontent.com/lfs/tunes.json?token=abc" =>
        fake_success_chunks(sample_dump.scan(/.{1,17}/m))
    }

    cache_store = TheSession::LocalCacheStore.new
    counts = with_stubbed_http(responses, requested_urls) do
      SyncTheSessionCacheJob.perform_now(cache_store: cache_store)
    end

    assert_equal responses.keys, requested_urls
    assert_equal({ tunes: 1, settings: 1 }, counts)
    assert_equal "The Kesh", cache_store.find_tune(7).name
  end

  test "raises when redirects exceed MAX_REDIRECTS" do
    loop_url = "https://github.com/adactio/TheSession-data/raw/main/json/tunes.json"
    responses = Hash.new { fake_redirect(loop_url) }

    error = assert_raises(RuntimeError) do
      with_stubbed_http(responses) do
        SyncTheSessionCacheJob.perform_now(dump_url: loop_url, cache_store: TheSession::LocalCacheStore.new)
      end
    end

    assert_match(/Too many redirects/, error.message)
  end

  test "refuses non-HTTPS redirect" do
    start_url = "https://github.com/adactio/TheSession-data/raw/main/json/tunes.json"
    responses = { start_url => fake_redirect("http://insecure.example.com/tunes.json") }

    error = assert_raises(RuntimeError) do
      with_stubbed_http(responses) do
        SyncTheSessionCacheJob.perform_now(dump_url: start_url, cache_store: TheSession::LocalCacheStore.new)
      end
    end

    assert_match(/non-HTTPS redirect/, error.message)
  end

  test "raises descriptive error on Git LFS pointer response" do
    pointer = "version https://git-lfs.github.com/spec/v1\noid sha256:deadbeef\nsize 12345678\n"

    assert_raises(TheSession::JsonArrayStreamParser::GitLfsPointerError) do
      SyncTheSessionCacheJob.perform_now(
        cache_store: TheSession::LocalCacheStore.new,
        fetcher: ->(_url) { pointer }
      )
    end
  end

  test "raises on non-success HTTP status" do
    url = "https://github.com/adactio/TheSession-data/raw/main/json/tunes.json"
    responses = { url => Net::HTTPNotFound.new("1.1", "404", "Not Found") }

    error = assert_raises(RuntimeError) do
      with_stubbed_http(responses) do
        SyncTheSessionCacheJob.perform_now(dump_url: url, cache_store: TheSession::LocalCacheStore.new)
      end
    end

    assert_match(/HTTP 404/, error.message)
  end

  private

  def fake_redirect(location)
    response = Net::HTTPFound.new("1.1", "302", "Found")
    response["location"] = location
    response
  end

  def fake_success_chunks(chunks)
    response = Net::HTTPOK.new("1.1", "200", "OK")
    response.define_singleton_method(:read_body) do |&block|
      chunks.each { |chunk| block.call(chunk) }
    end
    response
  end

  def with_stubbed_http(responses, requested_urls = [])
    original_start = Net::HTTP.method(:start)
    Net::HTTP.define_singleton_method(:start) do |host, port, use_ssl: false, **_opts, &block|
      scheme = use_ssl ? "https" : "http"
      fake_http = Object.new
      fake_http.define_singleton_method(:request) do |req, &req_block|
        default_port = use_ssl ? 443 : 80
        host_part = port == default_port ? host : "#{host}:#{port}"
        full_url = "#{scheme}://#{host_part}#{req.path}"
        requested_urls << full_url
        req_block.call(responses[full_url])
      end
      block.call(fake_http)
    end
    yield
  ensure
    Net::HTTP.define_singleton_method(:start, original_start)
  end
end
