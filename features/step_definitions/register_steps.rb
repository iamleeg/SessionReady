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

Given("I am on the landing page") do
  visit root_path
end

Given("a Musician with username {string} already exists") do |username|
  Capybara.using_session(:existing_musician) do
    visit root_path
    click_link "Create Account"
    fill_in "Username", with: username
    fill_in "Password", with: "existing-secret"
    fill_in "Confirm Password", with: "existing-secret"
    click_button "Create Account"
  end
end

When("I ask to create an account") do
  click_link "Create Account"
end

When("I provide username {string}, password {string}, and confirmation {string}") do |username, password, confirmation|
  fill_in "Username", with: username
  fill_in "Password", with: password
  fill_in "Confirm Password", with: confirmation
  click_button "Create Account"
end

Then("I should be signed in as {string}") do |username|
  assert page.has_content?(username), "Expected page to show signed-in Musician '#{username}'"
end

Then("I should have an empty Tunebook") do
  assert page.has_content?("Tunebook"), "Expected page to show the Musician's Tunebook"
  assert page.has_content?(/empty|no tunes/i), "Expected the Tunebook to be empty"
end

Then("I should be informed that the username is already taken") do
  assert page.has_content?(/already taken/i), "Expected message informing that the username is already taken"
end

Then("I should be informed that a username and password are required") do
  assert page.has_content?(/required|blank|missing/i), "Expected message informing that username and password are required"
end

Then("I should be informed that the password and confirmation do not match") do
  assert page.has_content?(/do not match/i), "Expected message informing that password and confirmation do not match"
end

Then("I should be asked for a username, password, and confirmation") do
  assert page.has_field?("Username"), "Expected a Username field"
  assert page.has_field?("Password"), "Expected a Password field"
  assert page.has_field?("Confirm Password"), "Expected a Confirm Password field"
end
