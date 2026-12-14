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

Given("the local thesession.org cache contains tune {int} {string} \\({word}) with 1 setting in {string}") do |tune_id, name, tune_type, key|
  body = <<~ABC.strip
    |:G2 GD EDEG|AGAB d2 Bd|eged BAGA|BAGE EDDE|
    G2 GD EDEG|AGAB d2 Bd|eged BAGA|BAGE EDD2:|
    |:eaag efge|dBBA B3z|eB B2 gBfB|eBBA B3z|
    eaag efge|dBBA B3z|eged BAGA|BAGE EDD2:|
  ABC

  Web::Container.the_session_cache_store.upsert_tune(
    tune_id: tune_id,
    name: name,
    tune_type: tune_type,
    settings: [
      { setting_id: tune_id * 10 + 1, key: key, meter: "4/4", abc: body }
    ]
  )
end

Given("the local thesession.org cache contains tune {int} {string} \\({word}) with settings in {string} and {string}") do |tune_id, name, tune_type, key1, key2|
  body1 = <<~ABC.strip
    |:D2|EBBA B2 EB|B2 AB dBAG|FDAD BDAD|FDAD dAFD|
    EBBA B2 EB|B2 AB defg|afec dBAF|DEFD E2:|
    |:gf|eB B2 efge|eB B2 gedB|A2 FA DAFA|A2 FA defg|
    eB B2 eBgB|eB B2 defg|afec dBAF|DEFD E2:|
  ABC
  body2 = <<~ABC.strip
    |:G2 GD EDEG|AGAB d2 Bd|eged BAGA|BAGE EDDE|
    G2 GD EDEG|AGAB d2 Bd|eged BAGA|BAGE EDD2:|
    |:eaag efge|dBBA B3z|eB B2 gBfB|eBBA B3z|
    eaag efge|dBBA B3z|eged BAGA|BAGE EDD2:|
  ABC

  Web::Container.the_session_cache_store.upsert_tune(
    tune_id: tune_id,
    name: name,
    tune_type: tune_type,
    settings: [
      { setting_id: tune_id * 10 + 1, key: key1, meter: "4/4", abc: body1 },
      { setting_id: tune_id * 10 + 2, key: key2, meter: "4/4", abc: body2 }
    ]
  )
end

Given("thesession.org cannot be reached for tune {int}") do |_tune_id|
  Web::Container.the_session_http_client_override = Class.new do
    def fetch_tune(_tune_id)
      Music::Ports::TheSessionCatalog::CatalogResult.failure(
        error_code: :fetch_failed,
        error_message: "The Tune could not be fetched from thesession.org."
      )
    end
  end.new
end

After do
  Web::Container.the_session_http_client_override = nil if Web::Container.respond_to?(:the_session_http_client_override=)
end

When("I submit thesession.org URL {string}") do |url|
  fill_in "thesession.org URL", with: url
  click_button "Import from thesession.org"
end

When("I choose the {string} setting") do |key|
  choose key
  click_button "Import Selected Setting"
end

Then("I should be informed that the URL is not a thesession.org URL") do
  assert page.has_content?(/not a thesession\.org url|valid thesession\.org url/i), "Expected invalid URL message"
end

Then("I should be informed that the Tune could not be fetched") do
  assert page.has_content?(/could not be fetched/i), "Expected fetch failure message"
end

Given("I prefer Dots displayed as {string}") do |label|
  click_link "Profile"
  choose label
  click_button "Save Preferences"
  assert page.has_checked_field?(label), "Expected Dots preference to be saved as '#{label}'"
  click_link "Tunebook"
end

Then("I should be asked to choose a setting for {string}") do |name|
  assert page.has_content?(name), "Expected tune name '#{name}' on setting selection page"
  assert page.has_button?("Import Selected Setting"), "Expected 'Import Selected Setting' button"
end

Then("the settings should be presented as engraved Dots") do
  fieldsets = page.all("fieldset")
  assert fieldsets.size >= 2, "Expected multiple setting options, found #{fieldsets.size}"
  fieldsets.each do |fieldset|
    assert fieldset.has_css?("[data-testid='sheet-music-score'][data-controller='abc-renderer']"),
           "Expected each setting to be rendered as engraved Dots with abc-renderer"
  end
end

Then("the settings should be presented as raw ABC Notation") do
  fieldsets = page.all("fieldset")
  assert fieldsets.size >= 2, "Expected multiple setting options, found #{fieldsets.size}"
  fieldsets.each do |fieldset|
    assert fieldset.has_no_css?("[data-testid='sheet-music-score']"),
           "Expected settings not to render engraved Dots when raw ABC Notation is preferred"
    assert fieldset.has_no_css?("[data-controller='abc-renderer']"),
           "Expected settings not to use abc-renderer when raw ABC Notation is preferred"
    assert fieldset.has_css?("pre"),
           "Expected each setting to display raw ABC Notation in a <pre> block"
  end
end

Then("I should have an empty Tunebook when I visit it") do
  visit tunebook_path
  assert page.has_content?(/empty|no tunes/i), "Expected Tunebook to be empty"
end
