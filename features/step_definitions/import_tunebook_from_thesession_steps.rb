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

class FakeTunebookHttpClient
  attr_reader :tune_fetch_count

  def initialize
    @member_tunebooks = {}
    @tunes = {}
    @tune_fetch_count = 0
  end

  def stub_member_tunebook(member_id, tune_ids)
    @member_tunebooks[member_id] = Music::Ports::TheSessionCatalog::TunebookResult.success(
      member_id: member_id,
      tune_ids: tune_ids
    )
  end

  def stub_member_failure(member_id)
    @member_tunebooks[member_id] = Music::Ports::TheSessionCatalog::TunebookResult.failure(
      error_code: :fetch_failed,
      error_message: "The Tunebook could not be fetched from thesession.org."
    )
  end

  def stub_tune(tune_id, entry)
    @tunes[tune_id] = entry
  end

  def fetch_member_tunebook(member_id)
    @member_tunebooks.fetch(member_id) do
      Music::Ports::TheSessionCatalog::TunebookResult.failure(
        error_code: :fetch_failed,
        error_message: "The Tunebook could not be fetched from thesession.org."
      )
    end
  end

  def fetch_tune(tune_id)
    @tune_fetch_count += 1
    entry = @tunes[tune_id]
    if entry
      Music::Ports::TheSessionCatalog::CatalogResult.success(tune_entry: entry)
    else
      Music::Ports::TheSessionCatalog::CatalogResult.failure(
        error_code: :fetch_failed,
        error_message: "The Tune could not be fetched from thesession.org."
      )
    end
  end
end

def uc04_fake_client
  unless Web::Container.the_session_http_client_override.is_a?(FakeTunebookHttpClient)
    Web::Container.the_session_http_client_override = FakeTunebookHttpClient.new
  end
  Web::Container.the_session_http_client_override
end

Given("the local thesession.org cache contains tune {int} {string} with 1 setting") do |tune_id, name|
  abc =
    if name == "Cooley's"
      "|:D2|EBBA B2EB|B2AB dBAG|FDAD BDAD|FDAD dAFD|EBBA B2EB|B2AB defg|afec dBAF|DEFD E2:|\n|:gf|eB~B2 eBgf|eB~B2 gedB|A2FA DAFA|A2FA defg|eB~B2 eBgf|eB~B2 defg|afec dBAF|DEFD E2:|"
    else
      "|:G3 GAB|ABA ABd|edd gdd|edB dBA|G3 GAB|ABA ABd|edd gdB|AGF G3:|\n|:B2B dBd|ege dBA|B2B dBG|ABA AGA|B2B dBd|ege dBd|gfg aga|bgf g3:|"
    end
  key = name == "Cooley's" ? "Edor" : "Gmaj"
  meter = name == "Cooley's" ? "4/4" : "6/8"
  tune_type = name == "Cooley's" ? "reel" : "jig"

  Web::Container.the_session_cache_store.upsert_tune(
    tune_id: tune_id,
    name: name,
    tune_type: tune_type,
    settings: [ { setting_id: tune_id * 10, key: key, meter: meter, abc: abc } ]
  )
end

Given("thesession.org member {int} has tunebook containing tunes {int} and {int}") do |member_id, id1, id2|
  uc04_fake_client.stub_member_tunebook(member_id, [ id1, id2 ])
end

Given("thesession.org member {int} has tunebook containing tunes {int}") do |member_id, id1|
  uc04_fake_client.stub_member_tunebook(member_id, [ id1 ])
end

Given("thesession.org member {int} fails to fetch") do |member_id|
  uc04_fake_client.stub_member_failure(member_id)
end

Given("thesession.org live API returns tune {int} {string} with 1 setting") do |tune_id, name|
  abc = "|:D2|EBBA B2EB|B2AB dBAG|FDAD BDAD|FDAD dAFD|EBBA B2EB|B2AB defg|afec dBAF|DEFD E2:|\n|:gf|eB~B2 eBgf|eB~B2 gedB|A2FA DAFA|A2FA defg|eB~B2 eBgf|eB~B2 defg|afec dBAF|DEFD E2:|"
  entry = Music::Ports::TheSessionCatalog::TuneEntry.new(
    tune_id: tune_id,
    name: name,
    tune_type: "reel",
    settings: [
      Music::Ports::TheSessionCatalog::SettingEntry.new(
        setting_id: tune_id * 10,
        key: "Edor",
        meter: "4/4",
        abc: abc
      )
    ]
  )
  uc04_fake_client.stub_tune(tune_id, entry)
end

When("I ask to import my Tunebook from thesession.org") do
  visit tunebook_path
  click_link "Import Tunebook from thesession.org"
end

When("I submit thesession.org Tunebook {string}") do |source|
  fill_in "thesession.org Member ID or Tunebook URL", with: source
  click_button "Find Tunebook"
end

Then("I should see that {int} tune(s) were/was found to import") do |count|
  assert page.has_content?(/#{count}\s+tune/i), "Expected preview to report #{count} tune(s) found"
end

When("I confirm importing the Tunebook") do
  adapter = ActiveJob::Base.queue_adapter
  previous = adapter.perform_enqueued_jobs
  adapter.perform_enqueued_jobs = true
  click_button "Import Tunes"
ensure
  adapter.perform_enqueued_jobs = previous
end

When("I cancel importing the Tunebook") do
  within("[data-testid='tunebook-import-preview']") do
    click_link "Cancel"
  end
end

Then("I should see confirmation that {int} tunes were imported") do |count|
  assert page.has_content?(/importing #{count} tune/i), "Expected confirmation that #{count} tunes are being imported"
  visit tunebook_path
end

Then("thesession.org live API should have been called {int} time for tune fetches") do |expected|
  assert_equal expected, uc04_fake_client.tune_fetch_count
end

Then("{string} should still have Dots {string}") do |title, expected_dots|
  musician = Web::Container.musician_repository.find_by_username("fiddler")
  tune = Web::Container.tunebook_repository.owned_by(musician).tunes.find { |t| t.title == title }
  assert_not_nil tune
  assert_equal expected_dots, tune.dots
end

Then("I should be informed that the Tunebook could not be fetched from thesession.org") do
  assert page.has_content?(/could not be fetched/i)
end
