require "uri"

module Music
  # Strict validator/parser for thesession.org Tune URLs (prevents SSRF).
  # Only accepts https://thesession.org/tunes/<id> (or http:// / www.thesession.org).
  class TheSessionUrl
    ALLOWED_HOSTS = %w[thesession.org www.thesession.org].freeze
    PATH_PATTERN = /\A\/tunes\/(\d+)\/?\z/
    FRAGMENT_PATTERN = /\Asetting(\d+)\z/

    attr_reader :tune_id, :setting_id

    def initialize(tune_id:, setting_id: nil)
      @tune_id = tune_id
      @setting_id = setting_id
    end

    def canonical_json_url
      "https://thesession.org/tunes/#{tune_id}?format=json"
    end

    def self.parse(raw_url)
      return nil unless raw_url.is_a?(String)

      trimmed = raw_url.strip
      return nil if trimmed.empty? || trimmed.include?("\0")

      uri = URI.parse(trimmed)
      return nil unless uri.is_a?(URI::HTTP)
      return nil unless uri.userinfo.nil?
      return nil unless ALLOWED_HOSTS.include?(uri.host&.downcase)

      match = PATH_PATTERN.match(uri.path.to_s)
      return nil unless match

      tune_id = match[1].to_i
      return nil unless tune_id > 0

      setting_id = nil
      if uri.fragment && (frag = FRAGMENT_PATTERN.match(uri.fragment))
        setting_id = frag[1].to_i
      end

      new(tune_id: tune_id, setting_id: setting_id)
    rescue URI::InvalidURIError
      nil
    end
  end
end
