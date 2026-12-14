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

require Rails.root.join("test/support/failure_injection").to_s

World(FailureInjection)

# --- The clock ---------------------------------------------------------------------------------------

Given("it is {string} UTC") do |time|
  @now = Time.find_zone!("UTC").parse(time)
  travel_to @now
end

def utc(time) = Time.find_zone!("UTC").parse(time)

# Moves the clock to when something happened, then back to the scenario's present.
def at(time)
  travel_to utc(time)
  yield
ensure
  travel_to @now if @now
end

# --- Musicians running into Errors -------------------------------------------------------------------
# Each of these provokes an unexpected failure in a real request (or job), by making one of SessionReady's
# stores fail, so that the Error is recorded just as it would be in production.

MUSICIAN_PASSWORD = "secret123"

# Each Musician has their own browser session, and signs in the first time they act in a scenario.
def as_musician(username)
  Capybara.using_session("musician #{username}") do
    visit root_path
    if page.has_link?("Log In", wait: 0)
      click_link "Log In"
      fill_in "Username", with: username
      fill_in "Password", with: MUSICIAN_PASSWORD
      click_button "Log In"
    end
    yield
  end
end

def unexpectedly
  yield
  flunk "Expected the request to fail unexpectedly"
rescue StandardError
  nil
end

Given("viewing a Tunebook failed unexpectedly with {string} for {string} at {string} UTC") do |message, username, time|
  at(time) do
    as_musician(username) do
      failing(Web::Container.tunebook_repository, :list_tunes, RuntimeError.new(message)) do
        unexpectedly { visit tunebook_path }
      end
    end
  end
end

Given("the local thesession.org cache cannot be read") do
  @thesession_cache_failure = "thesession.org cache unreadable"
end

Given("adding a Tune from thesession.org URL {string} failed unexpectedly for {string} at {string} UTC") do |url, username, time|
  at(time) do
    as_musician(username) do
      visit tunebook_path
      click_link "Add Tune"
      fill_in "thesession.org URL", with: url
      failing(Web::Container.the_session_cache_store, :find_tune, RuntimeError.new(@thesession_cache_failure)) do
        unexpectedly { click_button "Import from thesession.org" }
      end
    end
  end
end

# Solid Queue runs each job inside the Rails executor, which reports an Error that escapes the job.
Given("the background import of thesession.org member {int}'s Tunebook for {string} failed unexpectedly with {string} at {string} UTC") do |member_id, username, message, time|
  musician_id = Persistence::MusicianRecord.find_by!(username:).id
  at(time) do
    failing(Web::Container.musician_repository, :find_by_id, RuntimeError.new(message)) do
      unexpectedly do
        Rails.application.executor.wrap(source: "application.solid_queue") do
          ImportTunebookFromTheSessionJob.perform_now(musician_id:, member_id:)
        end
      end
    end
  end
end

Given("updating credentials failed unexpectedly for {string} changing password {string} to {string} at {string} UTC") do |username, current, new_password, time|
  # The failure repeats what it was given, so the report would contain the credentials if it recorded it.
  repeat_credentials = ->(raw, digest) { RuntimeError.new("could not compare #{raw} with #{digest}") }
  at(time) do
    as_musician(username) do
      click_link "Profile"
      click_link "Update Credentials"
      fill_in "Current Password", with: current
      fill_in "New Password", with: new_password
      fill_in "Confirm New Password", with: new_password
      failing(Web::Container.credential_manager, :verify_credentials, repeat_credentials) do
        unexpectedly { click_button "Update Credentials" }
      end
    end
  end
end

Given("changing the dots display preference failed unexpectedly with {string} for {string} at {string} UTC") do |message, username, time|
  at(time) do
    as_musician(username) do
      click_link "Profile"
      choose "ABC Notation"
      failing(Web::Container.musician_repository, :update_dots_display_mode, RuntimeError.new(message)) do
        unexpectedly { click_button "Save Preferences" }
      end
    end
  end
end

Given("{string} has tried to sign in with password {string}") do |username, password|
  Capybara.using_session(:musician) do
    visit root_path
    click_link "Log In"
    fill_in "Username", with: username
    fill_in "Password", with: password
    click_button "Log In"
    assert page.has_content?("Sign-in failed"), "Expected the sign-in to be refused"
  end
end

Given("someone has asked for a page that does not exist") do
  Capybara.using_session(:visitor) do
    visit "/no-such-page"
    assert_equal 404, page.status_code
  end
end

# --- Errors from the past ----------------------------------------------------------------------------
# Older Errors are set up directly in SessionReady's ErrorLog, as if they had been recorded then.

Given("SessionReady recorded {int} Error(s) in {string} at step {int} at {string} UTC") do |count, use_case, step, time|
  origin = Administration::ErrorOrigin.for_use_case(use_case)
  count.times do
    Web::Container.error_log.record(
      origin:,
      step: Administration::UseCaseStep.new(use_case: origin, number: step),
      occurred_at: utc(time),
      summary: "RuntimeError: recorded at #{time}",
      description: "recorded at #{time}",
      technical_detail: "app/domain/example.rb:1"
    )
  end
end

Given("Error Reports from before the previous week have been discarded") do
  PruneErrorReportsJob.perform_now
end

# --- The Administrator -------------------------------------------------------------------------------

ALL_ORIGINS = (1..19).map { |n| format("UC%02d", n) } + [ "Unattributed" ]

def use_case_row(use_case)
  find("[data-testid='use-case-errors'][data-use-case='#{use_case}']")
end

def error_report_rows
  all("[data-testid='error-report']").map do |row|
    %w[occurred-at step summary].map { |field| row.find("[data-testid='error-report-#{field}']").text.strip }
  end
end

When("I ask to see Errors") do
  click_link "Administration"
  click_link "Errors"
end

Then("I should see a weekly histogram of Errors:") do |table|
  bars = all("[data-testid='error-week']").map do |bar|
    [ bar["data-week-start"], bar.find("[data-testid='error-week-count']").text.strip ]
  end
  assert_equal table.rows, bars, "Expected one bar per week, oldest first, ending with the current week"
end

Then("I should see the Errors in each use case:") do |table|
  table.hashes.each do |expected|
    row = use_case_row(expected["use case"])
    assert_equal expected["Errors"], row.find("[data-testid='use-case-error-count']").text.strip,
      "Errors in #{expected["use case"]}"
    last_error = row.find("[data-testid='use-case-last-error']").text.strip
    if expected["most recent"].empty?
      assert_empty last_error, "Expected no most recent Error for #{expected["use case"]}"
    else
      assert_includes last_error, expected["most recent"]
    end
  end
end

Then("I should see every use case with no Errors") do
  listed = all("[data-testid='use-case-errors']").map { |row| row["data-use-case"] }
  assert_equal ALL_ORIGINS.sort, listed.sort, "Expected every use case, and Unattributed"
  ALL_ORIGINS.each do |use_case|
    assert_equal "0", use_case_row(use_case).find("[data-testid='use-case-error-count']").text.strip,
      "Errors in #{use_case}"
  end
end

Then("I should be told that there are no Error Reports to see") do
  assert page.has_content?("There are no Error Reports to see.")
end

When("I choose the use case {string}") do |use_case|
  use_case_row(use_case).first("a").click
end

Then("I should see these Error Reports, newest first:") do |table|
  expected = table.rows
  actual = error_report_rows
  assert_equal expected.size, actual.size, "Expected #{expected.size} Error Reports, got #{actual.inspect}"
  expected.zip(actual).each do |(occurred_at, step, summary), (shown_at, shown_step, shown_summary)|
    assert_includes shown_at, occurred_at
    assert_equal step, shown_step
    assert_equal summary, shown_summary
  end
end

Then("I should see {int} Error Report(s)") do |count|
  assert_equal count, all("[data-testid='error-report']").size
end

Then("I should be told that there are no Error Reports for that use case") do
  assert page.has_content?("There are no Error Reports for this use case.")
end

When("I choose the Error Report from {string}") do |occurred_at|
  report = all("[data-testid='error-report']").find do |row|
    row.find("[data-testid='error-report-occurred-at']").text.include?(occurred_at)
  end
  assert report, "Expected an Error Report from #{occurred_at}"
  report.first("a").click
end

Then("I should see the full Error Report:") do |table|
  within("[data-testid='error-report-detail']") do
    table.rows_hash.each do |field, value|
      shown = find("[data-testid='error-report-#{field.tr(" ", "-")}']").text.strip
      assert_includes shown, value, "Error Report #{field}"
    end
  end
end

Then("the Error Report should show where in SessionReady the Error occurred") do
  detail = find("[data-testid='error-report-technical-detail']").text
  assert_match(%r{app/\S+\.rb:\d+}, detail, "Expected the technical detail to name where the Error occurred")
end

When("I return to the list of Error Reports") do
  click_link "Back to Error Reports"
end

When("I return to the Errors in each use case") do
  click_link "Back to Errors"
end

Then("the Error Report should not contain {string} or {string}") do |first, second|
  text = find("[data-testid='error-report-detail']").text
  [ first, second ].each { |secret| assert_not_includes text, secret }
end

Then("the Error Report should not contain any stored credentials") do
  assert_no_match(/\$2[abxy]?\$\d{2}\$/, find("[data-testid='error-report-detail']").text)
end

When("I go directly to the Errors") do
  visit administration_errors_path
end

Then("I should not see any Errors") do
  assert_equal 404, page.status_code, "Expected the not-found page, so the Administration UI is not revealed"
  assert page.has_no_css?("[data-testid='error-week']"), "Expected no Error histogram"
end
