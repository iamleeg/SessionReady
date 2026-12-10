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

When("I ask to delete my account") do
  click_link "Profile"
  click_link "Delete Account"
end

Then("I should be warned that my Tunebook will be lost") do
  assert page.has_content?(/tunebook.*lost/i), "Expected warning that the Tunebook will be lost"
end

When("I confirm account deletion") do
  click_button "Confirm Delete Account"
end

When("I cancel account deletion") do
  click_link "Cancel"
end
