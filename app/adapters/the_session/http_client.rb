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
require "json"
require "uri"

module TheSession
  # Fetches a single tune from https://thesession.org/tunes/<id>?format=json.
  class HttpClient
    OPEN_TIMEOUT = 5
    READ_TIMEOUT = 10
    MAX_RESPONSE_BYTES = 512_000
    MAX_TUNEBOOK_PAGES = 100
    TUNEBOOK_PER_PAGE = 50
    USER_AGENT = "SessionReady/1.0 (+https://github.com/iamleeg/SessionReady)"

    def fetch_member_tunebook(member_id)
      id = Integer(member_id)
      tune_ids = []
      page = 1
      total_pages = 1

      while page <= total_pages && page <= MAX_TUNEBOOK_PAGES
        uri = URI.parse("https://thesession.org/members/#{id}/tunebook?format=json&perpage=#{TUNEBOOK_PER_PAGE}&page=#{page}")
        response = perform_get(uri)

        unless response.is_a?(Net::HTTPSuccess)
          return Music::Ports::TheSessionCatalog::TunebookResult.failure(
            error_code: :fetch_failed,
            error_message: "The Tunebook could not be fetched from thesession.org."
          )
        end

        if response.body.to_s.bytesize > MAX_RESPONSE_BYTES
          return Music::Ports::TheSessionCatalog::TunebookResult.failure(
            error_code: :fetch_failed,
            error_message: "The response from thesession.org was too large."
          )
        end

        data = JSON.parse(response.body)
        total_pages = [ data["pages"].to_i, 1 ].max
        Array(data["tunes"]).each do |t|
          tid = t["id"].to_i
          tune_ids << tid if tid > 0
        end
        page += 1
      end

      Music::Ports::TheSessionCatalog::TunebookResult.success(
        member_id: id,
        tune_ids: tune_ids.uniq
      )
    rescue StandardError
      Music::Ports::TheSessionCatalog::TunebookResult.failure(
        error_code: :fetch_failed,
        error_message: "The Tunebook could not be fetched from thesession.org."
      )
    end

    def fetch_tune(tune_id)
      uri = URI.parse("https://thesession.org/tunes/#{Integer(tune_id)}?format=json")
      response = perform_get(uri)

      unless response.is_a?(Net::HTTPSuccess)
        return Music::Ports::TheSessionCatalog::CatalogResult.failure(
          error_code: :fetch_failed,
          error_message: "The Tune could not be fetched from thesession.org."
        )
      end

      if response.body.to_s.bytesize > MAX_RESPONSE_BYTES
        return Music::Ports::TheSessionCatalog::CatalogResult.failure(
          error_code: :fetch_failed,
          error_message: "The response from thesession.org was too large."
        )
      end

      data = JSON.parse(response.body)
      name = data["name"].to_s.strip
      tune_type = data["type"].to_s.strip.presence
      raw_settings = Array(data["settings"])

      settings = raw_settings.filter_map do |s|
        sid = s["id"].to_i
        abc = s["abc"].to_s.strip
        next if sid <= 0 || abc.empty?

        Music::Ports::TheSessionCatalog::SettingEntry.new(
          setting_id: sid,
          key: s["key"].to_s.strip.presence,
          meter: nil,
          abc: abc
        )
      end

      if name.empty? || settings.empty?
        return Music::Ports::TheSessionCatalog::CatalogResult.failure(
          error_code: :fetch_failed,
          error_message: "The Tune could not be fetched from thesession.org."
        )
      end

      entry = Music::Ports::TheSessionCatalog::TuneEntry.new(
        tune_id: tune_id.to_i,
        name: name,
        tune_type: tune_type,
        settings: settings
      )
      Music::Ports::TheSessionCatalog::CatalogResult.success(tune_entry: entry)
    rescue StandardError
      Music::Ports::TheSessionCatalog::CatalogResult.failure(
        error_code: :fetch_failed,
        error_message: "The Tune could not be fetched from thesession.org."
      )
    end

    private

    def perform_get(uri)
      Net::HTTP.start(uri.host, uri.port, use_ssl: true, open_timeout: OPEN_TIMEOUT, read_timeout: READ_TIMEOUT) do |http|
        request = Net::HTTP::Get.new(uri.request_uri)
        request["User-Agent"] = USER_AGENT
        request["Accept"] = "application/json"
        http.request(request)
      end
    end
  end
end
