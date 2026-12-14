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
require "support/failure_injection"

# UC18: an unexpected Error in any use case is recorded, counted against that use case, at the step of
# the Musician's request; Errors the use cases handle are not.
class ErrorReportingTest < ActionDispatch::IntegrationTest
  include FailureInjection

  # Routes that no use case describes, so their Errors are Unattributed (UC18 R10).
  WITHOUT_USE_CASE = %w[home#index profiles#update rails/health#show].freeze

  setup do
    post registrations_path, params: { username: "fiddler", password: "secret123", password_confirmation: "secret123" }
  end

  def reports
    Persistence::ErrorReportRecord.order(:id)
  end

  test "every action a Musician can request is a step of a use case, apart from those no use case describes" do
    actions = Rails.application.routes.routes.filter_map do |route|
      controller, action = route.defaults.values_at(:controller, :action)
      next unless controller && action

      controller_class = "#{controller.camelize}Controller".safe_constantize
      [ "#{controller}##{action}", controller_class, action ] if controller_class && controller_class < ApplicationController
    end.uniq

    assert_operator actions.size, :>, 20
    undeclared = actions.reject { |_, controller_class, action| controller_class.use_case_steps.key?(action) }

    assert_equal WITHOUT_USE_CASE - [ "rails/health#show" ], undeclared.map(&:first).sort
  end

  test "records an unexpected Error against the use case, at the step of the request" do
    failing(Web::Container.tunebook_repository, :list_tunes, RuntimeError.new("disk on fire")) do
      assert_raises(RuntimeError) { get tunebook_path }
    end

    report = reports.sole
    assert_equal [ "uc09_view_tunebook", "uc09_view_tunebook", 1, "RuntimeError: disk on fire" ],
      [ report.origin, report.step_use_case, report.step_number, report.summary ]
    assert_equal 1, Persistence::ErrorTallyRecord.find_by!(origin: "uc09_view_tunebook").count
  end

  test "the step can depend on the request" do
    failing(Web::Container.tunebook_repository, :list_tunes, RuntimeError.new("disk on fire")) do
      assert_raises(RuntimeError) { get tunebook_path(sort: "title") }
    end

    assert_equal 3, reports.sole.step_number
  end

  test "never records the Musician's credentials from the request (R7)" do
    error = ->(raw, digest) { RuntimeError.new("could not compare #{raw} with #{digest}") }

    failing(Web::Container.credential_manager, :verify_credentials, error) do
      assert_raises(RuntimeError) do
        patch credentials_path, params: {
          current_password: "secret123", new_password: "newsecret456", new_password_confirmation: "newsecret456"
        }
      end
    end

    report = reports.sole
    assert_equal [ "uc14_update_credentials", 3 ], [ report.origin, report.step_number ]
    text = [ report.summary, report.description, report.technical_detail ].join("\n")
    assert_no_match(/secret123|newsecret456|\$2a\$|could not compare/, text)
    assert_equal "RuntimeError (message withheld: the request included credentials)", report.summary
  end

  test "only a request with a credentials field has its Error's message withheld" do
    failing(Web::Container.tunebook_repository, :list_tunes, ->(*, **) { RuntimeError.new("disk on fire") }) do
      assert_raises(RuntimeError) { get tunebook_path(sort: "title", passwordless: "no") }
      assert_raises(RuntimeError) { get tunebook_path(sort: "title") }
    end

    assert_equal [ "RuntimeError (message withheld: the request included credentials)", "RuntimeError: disk on fire" ],
      reports.pluck(:summary)
  end

  test "an outcome the use case handles as an alternative flow is not an Error (R1)" do
    post sign_in_path, params: { username: "fiddler", password: "wrong" }
    assert_response :unprocessable_entity

    post practice_path, params: { tune_id: "not-a-number" }
    assert_redirected_to suggestion_path

    assert_equal 0, reports.count
  end

  test "an unknown page is not an Error" do
    get "/no-such-page"

    assert_response :not_found
    assert_equal 0, reports.count
  end
end
