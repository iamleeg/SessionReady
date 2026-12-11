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

  Web::Container.tunebook_repository.add_tune(result.musician.tunebook.id, Music::Tune.new(title: tune_title))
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
