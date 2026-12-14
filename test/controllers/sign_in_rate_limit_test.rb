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

# UC02 A3 / R1: at most 10 sign-in attempts from one source in any 3 minutes.
class SignInRateLimitTest < ActionDispatch::IntegrationTest
  SOURCE = "203.0.113.7"
  OTHER_SOURCE = "198.51.100.9"

  setup do
    result = Web::Container.new.register_musician.call(
      username: "fiddler", credentials: "secret123", credentials_confirmation: "secret123"
    )
    assert result.success?
  end

  test "accepts 10 failed attempts from one source, then refuses the 11th without checking credentials" do
    10.times do |attempt|
      attempt_sign_in(password: "wrongpassword")
      assert_response :unprocessable_entity, "Attempt #{attempt + 1} should be checked and fail"
    end

    attempt_sign_in(password: "secret123")

    assert_response :too_many_requests
    assert_select "[role=alert]", text: /temporarily unavailable.*try again later/i
    assert_select "input[name=username][value=fiddler]"
    assert_not_signed_in
  end

  test "counts successful attempts as well as failed ones" do
    10.times do
      attempt_sign_in(password: "secret123")
      assert_response :redirect
    end

    attempt_sign_in(password: "secret123")

    assert_response :too_many_requests
  end

  test "accepts attempts from the source again once 3 minutes have passed" do
    11.times { attempt_sign_in(password: "wrongpassword") }
    assert_response :too_many_requests

    travel 3.minutes + 1.second

    attempt_sign_in(password: "secret123")
    assert_response :redirect
    get tunebook_path
    assert_response :success
  end

  test "still refuses attempts before 3 minutes have passed" do
    11.times { attempt_sign_in(password: "wrongpassword") }

    travel 2.minutes

    attempt_sign_in(password: "secret123")
    assert_response :too_many_requests
  end

  test "does not limit attempts from a different source" do
    11.times { attempt_sign_in(password: "wrongpassword") }
    assert_response :too_many_requests

    attempt_sign_in(password: "secret123", source: OTHER_SOURCE)

    assert_response :redirect
  end

  test "showing the sign-in page is not an attempt" do
    11.times { get new_sign_in_path, env: { "REMOTE_ADDR" => SOURCE } }
    assert_response :success

    attempt_sign_in(password: "secret123")
    assert_response :redirect
  end

  private

  def attempt_sign_in(password:, source: SOURCE)
    post sign_in_path, params: { username: "fiddler", password: password }, env: { "REMOTE_ADDR" => source }
  end

  def assert_not_signed_in
    get tunebook_path
    assert_redirected_to root_path
  end
end
