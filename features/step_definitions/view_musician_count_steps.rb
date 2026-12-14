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

# Becoming an Administrator happens outside SessionReady (a task or a change in the database), so the
# step sets the flag directly in the store, then signs in through UC02 like any other Musician (UC02 R2).
Given("I am signed in as the Administrator {string} with password {string}") do |username, password|
  result = Web::Container.new.register_musician.call(
    username: username, credentials: password, credentials_confirmation: password
  )
  assert result.success?, "Failed to create Musician '#{username}': #{result.error_message}"
  Persistence::MusicianRecord.find_by!(username: username).update!(administrator: true)

  visit root_path
  click_link "Log In"
  fill_in "Username", with: username
  fill_in "Password", with: password
  click_button "Log In"
  assert page.has_content?(username), "Expected to be signed in as '#{username}'"
end

Given("the Musician {string} with password {string} has deleted their account") do |username, password|
  Capybara.using_session(:other_musician) do
    visit root_path
    click_link "Log In"
    fill_in "Username", with: username
    fill_in "Password", with: password
    click_button "Log In"
    click_link "Profile"
    click_link "Delete Account"
    click_button "Confirm Delete Account"
  end
  assert_nil Persistence::MusicianRecord.find_by(username: username), "Expected '#{username}' to have been deleted"
end

When("a Musician registers with username {string} and password {string}") do |username, password|
  Capybara.using_session(:other_musician) do
    visit root_path
    click_link "Create Account"
    fill_in "Username", with: username
    fill_in "Password", with: password
    fill_in "Confirm Password", with: password
    click_button "Create Account"
  end
end

When("I ask to see the number of registered Musicians") do
  click_link "Administration"
end

Then("I should see that {int} Musicians are registered") do |count|
  assert_equal count.to_s, find("[data-testid='registered-musician-count']").text.strip
end

Then("I should not see any individual Musician's details") do
  %w[fiddler piper].each do |username|
    assert page.has_no_content?(username), "Expected no details of Musician '#{username}'"
  end
  assert page.has_no_content?("The Kesh Jig"), "Expected no Musician's Tunebook contents"
end

Then("I should not be offered the Administration UI") do
  assert page.has_no_link?("Administration"), "Expected no link to the Administration UI"
end

When("I go directly to the Administration UI") do
  visit administration_path
end

Then("I should not see the number of registered Musicians") do
  assert_equal 404, page.status_code, "Expected the not-found page, so the Administration UI is not revealed"
  assert page.has_no_css?("[data-testid='registered-musician-count']"), "Expected no Musician count"
end
