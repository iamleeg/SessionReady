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

class OpenGraphTest < ActionDispatch::IntegrationTest
  def assert_meta(property, content)
    assert_select "head meta[property='#{property}']", count: 1 do |(element)|
      assert_equal content, element["content"]
    end
  end

  test "home page has default Open Graph metadata" do
    get root_path

    assert_meta "og:type", "website"
    assert_meta "og:site_name", "SessionReady"
    assert_meta "og:title", "SessionReady"
    assert_meta "og:description", ApplicationHelper::DEFAULT_DESCRIPTION
    assert_meta "og:url", "http://www.example.com/"
    assert_meta "og:image", "http://www.example.com/og-image.png"
    assert_select "head meta[name='twitter:card'][content='summary_large_image']", count: 1
  end

  test "the preview image exists" do
    get "/og-image.png"

    assert_response :success
    assert_equal "image/png", response.media_type
  end

  test "pages supply their own title and description" do
    get new_registration_path

    assert_meta "og:title", "Create Account"
    assert_select "head meta[property='og:description'][content^='Create a SessionReady account']", count: 1
    assert_select "head meta[name='description'][content^='Create a SessionReady account']", count: 1
  end

  test "og:url leaves out the query string" do
    get new_sign_in_path(utm_source: "elsewhere")

    assert_meta "og:url", "http://www.example.com/sign_in/new"
  end

  test "og:url and og:image use https behind a TLS-terminating proxy" do
    get root_path, headers: { "X-Forwarded-Proto" => "https" }

    assert_meta "og:url", "https://www.example.com/"
    assert_meta "og:image", "https://www.example.com/og-image.png"
  end

  test "titles are escaped exactly once" do
    post registrations_path, params: { username: "fiddler", password: "secret123", password_confirmation: "secret123" }
    musician = Web::Container.musician_repository.find_by_username("fiddler")
    Web::Container.tunebook_repository.add_tune(Web::Container.tunebook_repository.owned_by(musician).id, Music::Tune.new(title: %(Cooley's "Jig" & Reel)))

    get suggestion_path

    assert_meta "og:title", %(Cooley's "Jig" & Reel)
  end

  test "link-preview crawlers are not turned away as unsupported browsers" do
    [
      "facebookexternalhit/1.1 (+http://www.facebook.com/externalhit_uatext.php)",
      "Twitterbot/1.0",
      "Slackbot-LinkExpanding 1.0 (+https://api.slack.com/robots)",
      # iMessage
      "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_11_1) AppleWebKit/601.2.4 (KHTML, like Gecko) Version/9.0.1 Safari/601.2.4 facebookexternalhit/1.1 Facebot Twitterbot/1.0"
    ].each do |user_agent|
      get root_path, headers: { "User-Agent" => user_agent }

      assert_response :success, user_agent
    end
  end
end
