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
require "support/test_id_assertions"

# UC18 — View Error Reports, through the web: only an Administrator can see Errors.
class ErrorReportsControllersTest < ActionDispatch::IntegrationTest
  include TestIdAssertions

  UC09 = "uc09_view_tunebook"

  setup do
    post registrations_path, params: { username: "fiddler", password: "secret123", password_confirmation: "secret123" }
    delete sign_in_path
  end

  def sign_in_as_administrator
    post registrations_path, params: { username: "admin", password: "secret123", password_confirmation: "secret123" }
    delete sign_in_path
    Persistence::MusicianRecord.find_by!(username: "admin").update!(administrator: true)
    post sign_in_path, params: { username: "admin", password: "secret123" }
  end

  def record_error(at: Time.current, origin: UC09)
    step = origin == Administration::ErrorOrigin::UNATTRIBUTED ? nil : Administration::UseCaseStep.new(use_case: origin, number: 1)
    Web::Container.error_log.record(origin:, step:, occurred_at: at, summary: "RuntimeError: boom",
      description: "boom", technical_detail: "app/x.rb:1")
  end

  test "a Musician who is not an Administrator gets the not-found page for every Error page" do
    report = record_error
    post sign_in_path, params: { username: "fiddler", password: "secret123" }

    [ administration_errors_path, administration_error_path("UC09"), administration_error_report_path(report.number) ].each do |path|
      get path
      assert_response :not_found, path
    end
  end

  test "the Administration page leads to the Errors" do
    sign_in_as_administrator
    get administration_path

    assert_select "a[href=?]", administration_errors_path, text: "Errors"
  end

  test "lists every use case and Unattributed, linking to each" do
    sign_in_as_administrator
    get administration_errors_path

    assert_response :success
    assert_select "[data-testid='use-case-errors']", count: Administration::ErrorOrigin::VALUES.size
    assert_select "[data-use-case='Unattributed'] a[href=?]", administration_error_path("Unattributed")
    assert_test_id "no-error-reports", text: "There are no Error Reports to see."
  end

  test "an unknown use case or Error Report is not found" do
    sign_in_as_administrator

    [ administration_error_path("UC99"), administration_error_path("uc09_view_tunebook"),
      administration_error_report_path(12345), administration_error_report_path("abc") ].each do |path|
      get path
      assert_response :not_found, path
    end
  end

  test "a use case with no recent Error Reports returns to the Errors in each use case (A2)" do
    record_error(at: 3.weeks.ago)
    sign_in_as_administrator

    get administration_error_path("UC09")

    assert_redirected_to administration_errors_path
    assert_equal "There are no Error Reports for this use case.", flash[:notice]
  end

  test "an Error Report shows its details and leads back to its use case's reports" do
    report = record_error(origin: Administration::ErrorOrigin::UNATTRIBUTED)
    sign_in_as_administrator

    get administration_error_report_path(report.number)

    assert_response :success
    assert_test_id "error-report-use-case", text: "Unattributed"
    assert_test_id "error-report-technical-detail", text: "app/x.rb:1"
    assert_select "a[href=?]", administration_error_path("Unattributed"), text: "Back to Error Reports"
  end

  test "looking at Errors changes nothing (R8)" do
    report = record_error
    sign_in_as_administrator

    assert_no_difference [ -> { Persistence::ErrorReportRecord.count }, -> { Persistence::ErrorTallyRecord.sum(:count) } ] do
      get administration_errors_path
      get administration_error_path("UC09")
      get administration_error_report_path(report.number)
    end
  end
end
