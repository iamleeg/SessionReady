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

class SignInRevocationTest < ActionDispatch::IntegrationTest
  setup do
    post registrations_path, params: {
      username: "fiddler", password: "oldsecret123", password_confirmation: "oldsecret123"
    }
    get tunebook_path
    assert_response :success
    @copied_cookies = cookies.to_hash
  end

  test "a copied cookie works only until the Musician logs out" do
    assert_signed_in browser_with_copied_cookies

    delete sign_in_path

    assert_signed_out browser_with_copied_cookies
  end

  test "a copied cookie stops working when the account is deleted" do
    assert_signed_in browser_with_copied_cookies

    post account_deletion_path

    assert_signed_out browser_with_copied_cookies
  end

  test "updating credentials signs out other browsers but not the current one" do
    other = open_session
    other.post sign_in_path, params: { username: "fiddler", password: "oldsecret123" }
    assert_signed_in other

    update_credentials(current: "wrongpass")
    assert_signed_in other

    update_credentials(current: "oldsecret123")
    assert_signed_out other
    assert_signed_in self
  end

  private

  def update_credentials(current:)
    patch credentials_path, params: {
      current_password: current,
      new_password: "newsecret456",
      new_password_confirmation: "newsecret456"
    }
  end

  def browser_with_copied_cookies
    open_session.tap do |browser|
      @copied_cookies.each { |name, value| browser.cookies[name] = value }
    end
  end

  def assert_signed_in(browser)
    browser.get tunebook_path
    assert_equal 200, browser.response.status
  end

  def assert_signed_out(browser)
    browser.get tunebook_path
    assert_equal 302, browser.response.status
    assert_equal root_url, browser.response.location
  end
end
