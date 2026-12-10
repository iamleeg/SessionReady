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

When("I ask to update my credentials") do
  click_link "Profile"
  click_link "Update Credentials"
end

When("I submit current password {string}, new password {string}, and confirmation {string}") do |current_pw, new_pw, confirmation|
  fill_in "Current Password", with: current_pw
  fill_in "New Password", with: new_pw
  fill_in "Confirm New Password", with: confirmation
  click_button "Update Credentials"
end

When("I cancel updating my credentials") do
  click_link "Cancel"
end

Then("I should be informed that my credentials were updated") do
  assert page.has_content?(/credentials updated/i), "Expected confirmation that credentials were updated"
end

Then("I should be informed that my current password is invalid") do
  assert page.has_content?(/current password is invalid|invalid current password/i), "Expected message that current password is invalid"
end

Then("I should be informed that the new password and confirmation do not match") do
  assert page.has_content?(/do not match/i), "Expected message that new password and confirmation do not match"
end

Then("I should be asked for my current password, new password, and confirmation") do
  assert page.has_field?("Current Password"), "Expected a Current Password field"
  assert page.has_field?("New Password"), "Expected a New Password field"
  assert page.has_field?("Confirm New Password"), "Expected a Confirm New Password field"
end
