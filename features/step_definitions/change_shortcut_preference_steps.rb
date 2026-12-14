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

When("I ask to see my Profile") do
  click_link "Profile"
  assert page.has_css?("h1", text: "Profile"), "Expected to see the Profile"
end

When("I ask to disable Shortcuts") do
  click_button "Disable Shortcuts"
end

When("I ask to enable Shortcuts") do
  click_button "Enable Shortcuts"
end

Given("I have disabled Shortcuts") do
  click_link "Profile"
  click_button "Disable Shortcuts"
  assert page.has_content?("Shortcuts disabled."), "Expected confirmation that Shortcuts were disabled"
end

When("I choose to have Dots displayed as {string}") do |label|
  choose label
  click_button "Save Preferences"
end

When("I move the keyboard focus to {string} and press Enter") do |control|
  find(:link_or_button, control).send_keys(:enter)
end

When("I move the keyboard focus to {string} and press Space") do |control|
  find(:link_or_button, control).send_keys(:space)
  # The confirmation that practice was recorded is that the page moves on to a fresh Suggestion
  assert page.has_content?("Last practised on"), "Expected practice to have been recorded"
end

Then("I should see that Shortcuts are enabled") do
  assert page.has_content?("Shortcuts are enabled"), "Expected Profile to show that Shortcuts are enabled"
  assert page.has_button?("Disable Shortcuts"), "Expected to be able to disable Shortcuts"
end

Then("I should see that Shortcuts are disabled") do
  assert page.has_content?("Shortcuts are disabled"), "Expected Profile to show that Shortcuts are disabled"
  assert page.has_button?("Enable Shortcuts"), "Expected to be able to enable Shortcuts"
end

Then("I should be informed that Shortcuts are disabled") do
  assert page.has_content?("Shortcuts disabled."), "Expected confirmation that Shortcuts were disabled"
end

Then("I should be informed that Shortcuts are enabled") do
  assert page.has_content?("Shortcuts enabled."), "Expected confirmation that Shortcuts were enabled"
end

Then("I should see that Dots are displayed as {string}") do |label|
  assert page.has_checked_field?(label), "Expected Dots to be displayed as '#{label}'"
end

Then("I should see Shortcut hints") do
  assert page.has_css?("[data-testid='suggested-tune-title']"), "Expected to see a Suggestion"
  assert page.has_css?("[aria-keyshortcuts]"), "Expected to see Shortcut hints"
end

Then("I should not see any Shortcut hints") do
  assert page.has_css?("[data-testid='suggested-tune-title']"), "Expected to see a Suggestion"
  assert page.has_no_css?("[aria-keyshortcuts]"), "Expected not to see any Shortcut hints"
end

Then("I should be offered on-screen controls to see the Dots and record practice") do
  assert page.has_link?("Show Dots"), "Expected to be able to see the Dots"
  assert page.has_button?("Record Practice Complete"), "Expected to be able to record practice"
  Music::Tune::CONFIDENCE_LABELS.each_value do |label|
    assert page.has_button?(label), "Expected to be able to record a Confidence of '#{label}'"
  end
end

Then("pressing any of the keys {string}, {string}, {string}, {string}, {string} or Space should do nothing") do |*keys|
  title = find("[data-testid='suggested-tune-title']").text
  # A mark that doesn't outlive the page it's made on, to reveal any navigation
  page.execute_script("document.querySelector('[data-testid=suggested-tune-title]').dataset.untouched = 'yes'")

  [ *keys, :space ].each do |key|
    page.driver.browser.action.send_keys(key).perform
    sleep 0.3 # long enough for a response to arrive, if there's going to be one
    assert page.has_css?("[data-untouched='yes']", text: title, wait: 0), "Expected pressing #{key} to do nothing"
  end

  musician = Web::Container.musician_repository.find_by_username("fiddler")
  assert Web::Container.tunebook_repository.owned_by(musician).tunes.none?(&:last_practised), "Expected no practice to have been recorded"
end

Then("pressing the key {string} should skip the suggested Tune") do |key|
  title = find("[data-testid='suggested-tune-title']").text
  page.driver.browser.action.send_keys(key).perform
  assert page.has_no_css?("[data-testid='suggested-tune-title']", text: title), "Expected '#{title}' to be skipped"
  assert page.has_css?("[data-testid='suggested-tune-title']"), "Expected another Suggestion"
end

Then("I should see the Dots as sheet music") do
  assert page.has_css?("[data-testid='sheet-music-score']"), "Expected the Dots to be displayed as sheet music"
end
