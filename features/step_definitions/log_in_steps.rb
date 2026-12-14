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

Given("a Musician with username {string} and password {string} exists") do |username, password|
  result = Web::Container.new.register_musician.call(
    username: username,
    credentials: password,
    credentials_confirmation: password
  )
  assert result.success?, "Failed to create Musician '#{username}': #{result.error_message}"
end

Given("a Musician with username {string} and password {string} exists with a Tune {string} in their Tunebook") do |username, password, tune_title|
  result = Web::Container.new.register_musician.call(
    username: username,
    credentials: password,
    credentials_confirmation: password
  )
  assert result.success?, "Failed to create Musician '#{username}': #{result.error_message}"

  Web::Container.tunebook_repository.add_tune(Web::Container.tunebook_repository.owned_by(result.musician).id, Music::Tune.new(title: tune_title))
end

When("I ask to sign in") do
  click_link "Log In"
end

When("I sign in with username {string} and password {string}") do |username, password|
  fill_in "Username", with: username
  fill_in "Password", with: password
  click_button "Log In"
end

When("I navigate to my Tunebook") do
  click_link "Tunebook"
end

Then("I should see a Suggestion for {string}") do |tune_title|
  assert page.has_content?(/suggested tune|suggestion/i), "Expected page to show a Suggestion"
  assert page.has_content?(tune_title), "Expected Suggestion to include '#{tune_title}'"
end

Then("I should be informed that sign-in failed") do
  assert page.has_content?(/invalid|failed/i), "Expected message informing that sign-in failed"
end

Then("I should be asked for a username and password to sign in") do
  assert page.has_field?("Username"), "Expected a Username field"
  assert page.has_field?("Password"), "Expected a Password field"
end

When("I fail to sign in {int} times with username {string} and password {string}") do |attempts, username, password|
  attempts.times do |attempt|
    fill_in "Username", with: username
    fill_in "Password", with: password
    click_button "Log In"
    assert page.has_content?(/invalid|failed/i),
      "Expected sign-in attempt #{attempt + 1} of #{attempts} to be checked and fail, not be refused"
  end
end

When("{int} minutes have passed") do |minutes|
  travel minutes.minutes, with_usec: true
end

Then("I should be informed that sign-in is temporarily unavailable") do
  assert page.has_content?(/temporarily unavailable/i), "Expected message that sign-in is temporarily unavailable"
  assert page.has_content?(/try again later/i), "Expected message inviting the Musician to try again later"
end

Then("I should not be signed in") do
  visit tunebook_path
  assert_equal root_path, current_path
  assert page.has_link?("Log In"), "Expected to be signed out and offered login"
end
