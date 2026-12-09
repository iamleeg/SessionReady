require "net/http"
require "json"
require "uri"

module TheSession
  # Fetches a single tune from https://thesession.org/tunes/<id>?format=json.
  class HttpClient
    OPEN_TIMEOUT = 5
    READ_TIMEOUT = 10
    MAX_RESPONSE_BYTES = 512_000
    USER_AGENT = "SessionReady/1.0 (+https://github.com/iamleeg/SessionReady)"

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
