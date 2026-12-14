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

# UC19. The clock, signing in as a Musician (as_musician), failure injection and the UC18 steps come from
# view_error_reports_steps.rb. Every lookup here is a real import, so it passes through the same code, and
# is counted the same way, as it would be in production.

def import_from_thesession(username, tune_id, time)
  at(time) do
    as_musician(username) do
      visit tunebook_path
      click_link "Add Tune"
      fill_in "thesession.org URL", with: "https://thesession.org/tunes/#{tune_id}"
      click_button "Import from thesession.org"
      yield if block_given?
    end
  end
end

def find_thesession_tunebook(username, member_id)
  as_musician(username) do
    visit tunebook_path
    click_link "Import Tunebook from thesession.org"
    fill_in "thesession.org Member ID or Tunebook URL", with: member_id.to_s
    click_button "Find Tunebook"
    assert page.has_css?("[data-testid='tunebook-import-preview']"), "Expected thesession.org member #{member_id}'s Tunebook"
    yield
  end
end

Given("{string} imported thesession.org tune {int} at {string} UTC") do |username, tune_id, time|
  import_from_thesession(username, tune_id, time) do
    assert page.has_no_content?(/could not be fetched/i), "Expected tune #{tune_id} to be imported"
  end
end

Given("{string} tried to import thesession.org tune {int} at {string} UTC") do |username, tune_id, time|
  import_from_thesession(username, tune_id, time) do
    assert page.has_content?(/could not be fetched/i), "Expected tune #{tune_id} not to be fetched"
  end
end

Given("{string} imported thesession.org member {int}'s Tunebook at {string} UTC") do |username, member_id, time|
  at(time) do
    find_thesession_tunebook(username, member_id) do
      adapter = ActiveJob::Base.queue_adapter
      previous = adapter.perform_enqueued_jobs
      adapter.perform_enqueued_jobs = true
      begin
        click_button "Import Tunes"
      ensure
        adapter.perform_enqueued_jobs = previous
      end
    end
  end
end

Given("{string} looked for thesession.org member {int}'s Tunebook but did not import it at {string} UTC") do |username, member_id, time|
  at(time) do
    find_thesession_tunebook(username, member_id) do
      within("[data-testid='tunebook-import-preview']") { click_link "Cancel" }
    end
  end
end

Given("the local thesession.org cache was refreshed from thesession.org's data at {string} UTC") do |time|
  dump = [
    { tune_id: 10935, setting_id: 109351, name: "The Banshee", type: "reel", mode: "Gmajor", meter: "4/4",
      abc: "|:G2 GD EDEG|AGAB d2 Bd:|" },
    { tune_id: 3, setting_id: 31, name: "The Silver Spear", type: "reel", mode: "Dmajor", meter: "4/4",
      abc: "|:FA (3AAA BAFA|dfed BddA:|" }
  ].to_json
  at(time) { SyncTheSessionCacheJob.perform_now(fetcher: ->(_url) { dump }) }
end

# Every lookup is recorded in the CacheLookupLog; make every attempt to record one fail until the scenario
# ends, as if its store could not be written to.
Given("lookups cannot be counted") do
  log = Web::Container.cache_lookup_log
  log.define_singleton_method(:record_lookup) { |**| raise "cache lookup log unwritable" }
  @restore_cache_lookup_log = -> { log.singleton_class.remove_method(:record_lookup) }
end

After { @restore_cache_lookup_log&.call }

Then("{string}'s Tunebook should include {string}") do |username, title|
  musician = Persistence::MusicianRecord.find_by!(username:)
  titles = Web::Container.tunebook_repository.find_for_owner(musician.id).tunes.map(&:title)
  assert_includes titles, title
end

When("I ask to see thesession.org cache performance") do
  click_link "Administration"
  click_link "thesession.org Cache"
end

When("I go directly to thesession.org cache performance") do
  visit administration_cache_performance_path
end

Then("I should see a weekly histogram of lookups:") do |table|
  bars = all("[data-testid='lookup-week']").map do |bar|
    [ bar["data-week-start"],
      bar.find("[data-testid='lookup-week-hits']").text.strip,
      bar.find("[data-testid='lookup-week-misses']").text.strip,
      bar.find("[data-testid='lookup-week-hit-proportion']").text.strip ]
  end
  assert_equal table.rows, bars, "Expected one bar per week, oldest first, ending with the current week"
end

Then(/^I should see totals of (\d+) Cache Hits? and (\d+) Cache Miss(?:es)?, with (\d+%) hits$/) do |hits, misses, proportion|
  within("[data-testid='lookup-totals']") do
    assert_equal hits.to_s, find("[data-testid='lookup-total-hits']").text.strip
    assert_equal misses.to_s, find("[data-testid='lookup-total-misses']").text.strip
    assert_equal proportion, find("[data-testid='lookup-total-hit-proportion']").text.strip
  end
end

Then("I should be told that there are no lookups to report") do
  assert page.has_content?("There are no lookups to report.")
end

Then("I should not see any totals") do
  assert page.has_no_css?("[data-testid='lookup-totals']"), "Expected no totals when there are no lookups (A1)"
end

Then("I should not see any cache performance") do
  assert_equal 404, page.status_code, "Expected the not-found page, so the Administration UI is not revealed"
  assert page.has_no_css?("[data-testid='lookup-week']"), "Expected no histogram of lookups"
end
