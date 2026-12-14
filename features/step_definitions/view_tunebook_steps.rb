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

Given("my Tunebook contains a full Tune {string} in {string} {string}, type {string}, time signature {int}\\/{int}, length {int}, Dots {string}, practised on {string}, Confidence {int}") do |title, tonic, mode, tune_type, beats, unit, length, dots, last_practised, confidence|
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  assert_not_nil musician, "Expected Musician 'fiddler' to exist"
  Web::Container.tunebook_repository.add_tune(
    Web::Container.tunebook_repository.owned_by(musician).id,
    Music::Tune.new(
      title: title,
      key_tonic: tonic,
      key_mode: mode,
      tune_type: tune_type,
      beats_per_bar: beats,
      beat_unit: unit,
      length: length,
      dots: dots,
      last_practised: last_practised,
      confidence: confidence
    )
  )
end

When("I view my Tunebook") do
  visit tunebook_path
end

Then("the Tunebook row for {string} should show key {string}, meter {string}, length {string}, Dots {string}, Last Practised {string}, and Confidence {string}") do |title, key_label, meter_label, length_label, dots, last_practised, confidence|
  row = find("[data-testid='tunebook-tune']", text: title)
  assert_includes row.text, key_label
  assert_includes row.text, meter_label
  assert_includes row.text, length_label
  assert_includes row.text, dots
  assert_includes row.text, last_practised
  assert_includes row.text, confidence
end

Then("the Tunebook row for {string} should have an empty Last Practised and no Confidence") do |title|
  row = find("[data-testid='tunebook-tune']", text: title)
  last_practised_cell = row.find("[data-testid='tune-last-practised']")
  confidence_cell = row.find("[data-testid='tune-confidence']")
  assert_equal "", last_practised_cell.text.strip
  assert_equal "", confidence_cell.text.strip
end

Then("the empty Tunebook should invite me to add Tunes or import from thesession.org") do
  assert_equal tunebook_path, current_path
  assert page.has_content?(/empty/i), "Expected empty Tunebook message"
  assert page.has_link?("Add Tune"), "Expected 'Add Tune' link"
  assert page.has_content?(/thesession\.org/i), "Expected invitation to import from thesession.org"
end

Given("my Tunebook contains {int} Tunes") do |count|
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  assert_not_nil musician, "Expected Musician 'fiddler' to exist"
  now = Time.current
  rows = (1..count).map do |i|
    { tunebook_id: Web::Container.tunebook_repository.owned_by(musician).id, title: format("Tune %03d", i), created_at: now, updated_at: now }
  end
  Persistence::TuneRecord.insert_all!(rows)
end

When("I sort the Tunebook by {string}") do |column_label|
  find("th a", text: /\A#{Regexp.escape(column_label)}/).click
end

When("I go to the next page of my Tunebook") do
  within("[data-testid='tunebook-pagination']") do
    click_link "Next"
  end
end

Then("the Tunebook should list Tunes in order: {string}, {string}, {string}") do |t1, t2, t3|
  titles = all("[data-testid='tunebook-tune'] th[scope='row']").map { |cell| cell.text.strip }
  assert_equal [ t1, t2, t3 ], titles
end

Then("I should see {int} Tunes on page {int} of {int}") do |expected_count, expected_page, expected_total_pages|
  assert_equal expected_count, all("[data-testid='tunebook-tune']").size
  assert_includes find("[data-testid='tunebook-pagination']").text, "Page #{expected_page} of #{expected_total_pages}"
end
