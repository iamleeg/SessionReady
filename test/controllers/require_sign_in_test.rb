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

class RequireSignInTest < ActionDispatch::IntegrationTest
  SIGNED_OUT_CONTROLLERS = %w[home sign_ins registrations].freeze

  test "every action outside the signed-out controllers redirects to the landing page" do
    guarded = Rails.application.routes.routes.select do |route|
      controller = "#{route.defaults[:controller].to_s.camelize}Controller".safe_constantize
      controller && controller < ApplicationController &&
        SIGNED_OUT_CONTROLLERS.exclude?(route.defaults[:controller])
    end
    assert_not_empty guarded

    guarded.each do |route|
      path = route.path.spec.to_s.sub("(.:format)", "").sub(":id", "1")
      process route.verb.downcase.to_sym, path
      assert_redirected_to root_path, "#{route.verb} #{path} should require sign-in"
    end
  end

  test "the landing, registration, and sign-in pages are available when signed out" do
    [ root_path, new_registration_path, new_sign_in_path ].each do |path|
      get path
      assert_response :success, "#{path} should not require sign-in"
    end
  end
end
