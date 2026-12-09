require "test_helper"

module Music
  class TheSessionUrlTest < ActiveSupport::TestCase
    test "parses valid thesession.org tune URLs and produces canonical JSON URL" do
      url = Music::TheSessionUrl.parse("https://thesession.org/tunes/10935")
      assert_not_nil url
      assert_equal 10935, url.tune_id
      assert_nil url.setting_id
      assert_equal "https://thesession.org/tunes/10935?format=json", url.canonical_json_url

      with_setting = Music::TheSessionUrl.parse("https://www.thesession.org/tunes/1/#setting2345")
      assert_equal 1, with_setting.tune_id
      assert_equal 2345, with_setting.setting_id
    end

    test "rejects non-thesession.org hosts, SSRF lookalikes, userinfo, and invalid paths" do
      [
        "https://example.com/tunes/10935",
        "https://thesession.org.evil.com/tunes/10935",
        "https://user@thesession.org/tunes/10935",
        "https://thesession.org/tunes/abc",
        "https://thesession.org/tunes/0",
        "https://thesession.org/discussions/10935",
        "ftp://thesession.org/tunes/10935",
        "",
        nil
      ].each do |bad|
        assert_nil Music::TheSessionUrl.parse(bad), "Expected nil for #{bad.inspect}"
      end
    end
  end
end
