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

require "test_helper"

# UC19 — View thesession.org Cache Performance, through the web: only an Administrator can see it.
class CachePerformancesControllerTest < ActionDispatch::IntegrationTest
  NOW = Time.utc(2026, 12, 16, 12)

  setup do
    travel_to NOW
    post registrations_path, params: { username: "fiddler", password: "secret123", password_confirmation: "secret123" }
    delete sign_in_path
  end

  def sign_in_as_administrator
    post registrations_path, params: { username: "admin", password: "secret123", password_confirmation: "secret123" }
    delete sign_in_path
    Persistence::MusicianRecord.find_by!(username: "admin").update!(administrator: true)
    post sign_in_path, params: { username: "admin", password: "secret123" }
  end

  def record(outcome, at: NOW) = Web::Container.cache_lookup_log.record_lookup(outcome:, occurred_at: at)

  test "a Musician who is not an Administrator gets the not-found page" do
    post sign_in_path, params: { username: "fiddler", password: "secret123" }
    get administration_cache_performance_path

    assert_response :not_found
  end

  test "the Administration page leads to cache performance" do
    sign_in_as_administrator
    get administration_path

    assert_select "a[href=?]", administration_cache_performance_path, text: "thesession.org Cache"
  end

  test "an Administrator sees each week's Cache Hits, Cache Misses and whole-percentage proportion, then the totals" do
    record(Administration::LookupOutcome::HIT, at: NOW - 8.days)
    2.times { record(Administration::LookupOutcome::HIT) }
    record(Administration::LookupOutcome::MISS)
    sign_in_as_administrator
    get administration_cache_performance_path

    assert_response :success
    assert_select "[data-testid='lookup-week']", 2
    assert_select "[data-testid='lookup-week'][data-week-start='2026-12-13'] [data-testid='lookup-week-hit-proportion']", "67%"
    assert_select "[data-testid='lookup-total-hit-proportion']", "75%"
    assert_select "[data-testid='no-lookups']", 0
  end

  test "with no lookups, an Administrator is told so and sees no totals (A1)" do
    sign_in_as_administrator
    get administration_cache_performance_path

    assert_select "[data-testid='lookup-week-hit-proportion']", "—"
    assert_select "[data-testid='no-lookups']", "There are no lookups to report."
    assert_select "[data-testid='lookup-totals']", 0
  end

  test "looking does not count a lookup (R7)" do
    sign_in_as_administrator
    2.times { get administration_cache_performance_path }

    assert_empty Web::Container.cache_lookup_log.tallies
  end
end
