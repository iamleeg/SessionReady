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

Feature: UC19 — View thesession.org Cache Performance
  As an Administrator
  I want to see how often SessionReady finds a Tune it needs in its local copy of thesession.org's data,
  and how often it has to fetch the Tune from thesession.org itself
  So that I can judge whether the cache is up to date and whether we are placing avoidable load on thesession.org

  # Weeks run from 00:00 UTC on Sunday (R5). In every scenario it is Wednesday 16 December 2026, so the
  # current week starts on Sunday 13 December and the previous week on Sunday 6 December.
  # Every lookup is a real import by "fiddler": a Tune in the local cache is a Cache Hit, and a Tune that
  # has to come from thesession.org is a Cache Miss (R2).

  Background:
    Given it is "2026-12-16 12:00" UTC
    And a Musician with username "fiddler" and password "secret123" exists
    And the local thesession.org cache contains tune 10935 "The Banshee" with 1 setting
    And the local thesession.org cache contains tune 1 "The Kesh" with 1 setting
    And thesession.org live API returns tune 2 "Cooley's" with 1 setting

  Scenario: Basic flow — Administrator sees Cache Hits and Cache Misses week by week, and in total
    Given "fiddler" imported thesession.org tune 10935 at "2026-12-08 10:00" UTC
    And "fiddler" imported thesession.org tune 2 at "2026-12-09 10:00" UTC
    And "fiddler" imported thesession.org tune 1 at "2026-12-15 09:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see thesession.org cache performance
    Then I should see a weekly histogram of lookups:
      | week starting | Cache Hits | Cache Misses | hits |
      | 2026-12-06    | 1          | 1            | 50%  |
      | 2026-12-13    | 1          | 0            | 100% |
    And I should see totals of 2 Cache Hits and 1 Cache Miss, with 67% hits

  Scenario: A1 — No lookups
    Given I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see thesession.org cache performance
    Then I should see a weekly histogram of lookups:
      | week starting | Cache Hits | Cache Misses | hits |
      | 2026-12-13    | 0          | 0            | —    |
    And I should be told that there are no lookups to report
    And I should not see any totals

  Scenario: A2, R6 — A week with no lookups has a bar, with no proportion
    Given "fiddler" imported thesession.org tune 10935 at "2026-11-25 10:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see thesession.org cache performance
    Then I should see a weekly histogram of lookups:
      | week starting | Cache Hits | Cache Misses | hits |
      | 2026-11-22    | 1          | 0            | 100% |
      | 2026-11-29    | 0          | 0            | —    |
      | 2026-12-06    | 0          | 0            | —    |
      | 2026-12-13    | 0          | 0            | —    |
    And I should see totals of 1 Cache Hit and 0 Cache Misses, with 100% hits

  Scenario: R1 — Each Tune in an imported Tunebook is a lookup
    Given thesession.org member 7 has tunebook containing tunes 10935 and 2
    And "fiddler" imported thesession.org member 7's Tunebook at "2026-12-14 10:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see thesession.org cache performance
    Then I should see a weekly histogram of lookups:
      | week starting | Cache Hits | Cache Misses | hits |
      | 2026-12-13    | 1          | 1            | 50%  |

  Scenario: R2 — A Tune fetched from thesession.org is a Cache Miss, and is then in the cache
    Given a Musician with username "piper" and password "secret123" exists
    And "fiddler" imported thesession.org tune 2 at "2026-12-14 10:00" UTC
    And "piper" imported thesession.org tune 2 at "2026-12-14 11:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see thesession.org cache performance
    Then I should see a weekly histogram of lookups:
      | week starting | Cache Hits | Cache Misses | hits |
      | 2026-12-13    | 1          | 1            | 50%  |

  Scenario: R2 — A Cache Miss is counted even when thesession.org cannot be reached
    Given thesession.org cannot be reached for tune 999999
    And "fiddler" tried to import thesession.org tune 999999 at "2026-12-14 10:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see thesession.org cache performance
    Then I should see a weekly histogram of lookups:
      | week starting | Cache Hits | Cache Misses | hits |
      | 2026-12-13    | 0          | 1            | 0%   |

  Scenario: R3 — Finding a Musician's Tunebook on thesession.org is not a lookup
    Given thesession.org member 7 has tunebook containing tunes 10935 and 2
    And "fiddler" looked for thesession.org member 7's Tunebook but did not import it at "2026-12-14 10:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see thesession.org cache performance
    Then I should be told that there are no lookups to report

  Scenario: R4 — Refreshing the cache from thesession.org's data is not a lookup
    Given the local thesession.org cache was refreshed from thesession.org's data at "2026-12-14 03:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see thesession.org cache performance
    Then I should be told that there are no lookups to report

  Scenario: R5 — A week starts at 00:00 UTC on Sunday
    Given "fiddler" imported thesession.org tune 10935 at "2026-12-12 23:59" UTC
    And "fiddler" imported thesession.org tune 1 at "2026-12-13 00:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see thesession.org cache performance
    Then I should see a weekly histogram of lookups:
      | week starting | Cache Hits | Cache Misses | hits |
      | 2026-12-06    | 1          | 0            | 100% |
      | 2026-12-13    | 1          | 0            | 100% |

  Scenario: R7 — Looking at cache performance does not change the counts
    Given "fiddler" imported thesession.org tune 10935 at "2026-12-15 10:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see thesession.org cache performance
    And I ask to see thesession.org cache performance
    Then I should see a weekly histogram of lookups:
      | week starting | Cache Hits | Cache Misses | hits |
      | 2026-12-13    | 1          | 0            | 100% |
    And I should see totals of 1 Cache Hit and 0 Cache Misses, with 100% hits

  Scenario: R8 — A lookup that cannot be counted still succeeds, and is not an Error
    Given lookups cannot be counted
    And "fiddler" imported thesession.org tune 10935 at "2026-12-15 10:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see thesession.org cache performance
    Then I should be told that there are no lookups to report
    And "fiddler"'s Tunebook should include "The Banshee"
    When I ask to see Errors
    Then I should see every use case with no Errors

  Scenario: A Musician who is not an Administrator cannot see cache performance
    Given "fiddler" imported thesession.org tune 10935 at "2026-12-15 10:00" UTC
    And I am signed in as "fiddle_learner" with password "secret123"
    When I go directly to thesession.org cache performance
    Then I should not see any cache performance
