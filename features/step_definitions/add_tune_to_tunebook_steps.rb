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

Given("my Tunebook already contains a Tune titled {string}") do |title|
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  assert_not_nil musician, "Expected Musician 'fiddler' to exist"
  Web::Container.tunebook_repository.add_tune(Web::Container.tunebook_repository.owned_by(musician).id, Music::Tune.new(title: title))
  visit tunebook_path
end

When("I ask to add a Tune to my Tunebook") do
  click_link "Add Tune"
end

When("I enter Tune details with Title {string}, Tonic {string}, Mode {string}, Type {string}, Length {string}, and Dots {string}") do |title, tonic, mode, tune_type, length, dots|
  fill_in "Title", with: title
  select tonic, from: "Tonic Note"
  select mode, from: "Mode"
  select tune_type, from: "Type"
  select length, from: "Length"
  fill_in "Dots", with: dots
  click_button "Add Tune"
end

When("I enter Tune details with Title {string}, Tonic {string}, Mode {string}, Type {string}, and custom Length {string}") do |title, tonic, mode, tune_type, custom_length|
  fill_in "Title", with: title
  select tonic, from: "Tonic Note"
  select mode, from: "Mode"
  select tune_type, from: "Type"
  select "Custom", from: "Length"
  fill_in "Custom Length", with: custom_length
  click_button "Add Tune"
end

When("I enter a Tune with Title {string}") do |title|
  fill_in "Title", with: title
  click_button "Add Tune"
end

When("I cancel adding the Tune") do
  click_link "Cancel"
end

When("I submit ABC Notation:") do |abc_text|
  fill_in "ABC Notation", with: abc_text
  click_button "Add from ABC"
end

Then("my Tunebook should include {string}") do |title|
  assert page.has_content?("Tunebook"), "Expected to be on the Tunebook view"
  assert page.has_content?(title), "Expected Tunebook to include '#{title}'"
end

Then("{string} should have key {string} {string}, type {string}, time signature {int}\\/{int}, length {int}, and no Last Practised or Confidence") do |title, tonic, mode, tune_type, beats, unit, length|
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  tune = Web::Container.tunebook_repository.owned_by(musician).tunes.find { |t| t.title == title }
  assert_not_nil tune, "Expected Tune '#{title}' in Tunebook"
  assert_equal tonic, tune.key_tonic
  assert_equal mode, tune.key_mode
  assert_equal tune_type, tune.tune_type
  assert_equal beats, tune.beats_per_bar
  assert_equal unit, tune.beat_unit
  assert_equal length, tune.length
  assert_nil tune.last_practised, "Expected no Last Practised on newly added Tune"
  assert_nil tune.confidence, "Expected no Confidence on newly added Tune"
end

Then("I should be informed that a Tune with that Title already exists") do
  assert page.has_content?(/already exists|duplicate/i), "Expected duplicate Title message"
end

Then("I should be asked to enter Tune details") do
  assert page.has_field?("Title"), "Expected a Title field"
end

Then("I should be informed that the ABC Notation could not be parsed") do
  assert page.has_content?(/could not be parsed|invalid abc|missing/i), "Expected ABC parse error message"
end
