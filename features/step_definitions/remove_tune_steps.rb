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

When("I ask to remove {string} from my Tunebook") do |title|
  @removing_title = title
  row = find("[data-testid='tunebook-tune']", text: title)
  within(row) do
    assert page.has_selector?("details[data-testid='remove-tune-controls'] summary", text: "Remove…")
  end
end

Then("I should be asked to confirm removing {string}") do |title|
  assert_equal tunebook_path, current_path
  row = find("[data-testid='tunebook-tune']", text: title)
  within(row) do
    assert page.has_selector?("details[data-testid='remove-tune-controls']", text: "Remove #{title}?", visible: :all),
           "Expected inline confirmation for '#{title}'"
    assert page.has_button?("Confirm Remove", visible: :all), "Expected inline 'Confirm Remove' button"
  end
end

When("I confirm removing the Tune") do
  row = find("[data-testid='tunebook-tune']", text: @removing_title)
  within(row) do
    find("button", text: "Confirm Remove", visible: :all).click
  end
end

When("I cancel removing the Tune") do
  # Musician closes the disclosure triangle without confirming; stay on the Tunebook view.
  visit tunebook_path
end

Then("my Tunebook should not include {string}") do |title|
  assert_not page.has_selector?("[data-testid='tunebook-tune']", text: title),
             "Expected Tunebook NOT to include '#{title}'"
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  assert_not_includes Web::Container.tunebook_repository.owned_by(musician).tunes.map(&:title), title
end
