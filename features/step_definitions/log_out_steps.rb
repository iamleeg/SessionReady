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

Given("I am signed in as {string} with password {string}") do |username, password|
  visit root_path
  click_link "Create Account"
  fill_in "Username", with: username
  fill_in "Password", with: password
  fill_in "Confirm Password", with: password
  click_button "Create Account"
  assert page.has_content?(username), "Expected to be signed in as '#{username}'"
end

When("I ask to sign out") do
  click_link "Profile"
  click_button "Log Out"
end

Then("I should be on the default view offering registration or login") do
  assert_equal root_path, current_path
  assert page.has_link?("Create Account"), "Expected landing page to offer registration (UC01)"
  assert page.has_link?("Log In"), "Expected landing page to offer login (UC02)"
end

Then("my Tunebook should no longer be accessible") do
  visit tunebook_path
  assert_equal root_path, current_path
  assert page.has_link?("Log In"), "Expected redirect to landing page when signed out"
end
