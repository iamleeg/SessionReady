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

Feature: UC04 — Import Tunebook from thesession.org
  As a signed-in Musician
  I want to import my thesession.org Tunebook using my Member ID or Tunebook URL
  So that I can bootstrap my SessionReady Tunebook using the local cache first

  Scenario: Basic flow — Imports Tunes from thesession.org using local cache first and live API on cache miss
    Given I am signed in as "fiddler" with password "secret123"
    And the local thesession.org cache contains tune 10935 "The Kesh Jig" with 1 setting
    And thesession.org member 56194 has tunebook containing tunes 10935 and 20001
    And thesession.org live API returns tune 20001 "Cooley's" with 1 setting
    When I ask to import my Tunebook from thesession.org
    And I submit thesession.org Tunebook "https://thesession.org/members/56194/tunebook"
    Then I should see that 2 tunes were found to import
    When I confirm importing the Tunebook
    Then I should see confirmation that 2 tunes were imported
    And my Tunebook should include "The Kesh Jig"
    And my Tunebook should include "Cooley's"
    And thesession.org live API should have been called 1 time for tune fetches

  Scenario: Enriches existing title-only Tune and preserves practice history while skipping fully populated duplicates
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains a Tune titled "The Kesh Jig" practised on "2026-12-01T10:00:00Z" with Confidence 2
    And my Tunebook contains "Cooley's" in "E" "dorian", type "reel", time signature 4/4, with Dots "custom dots"
    And the local thesession.org cache contains tune 10935 "The Kesh Jig" with 1 setting
    And the local thesession.org cache contains tune 20001 "Cooley's" with 1 setting
    And thesession.org member 56194 has tunebook containing tunes 10935 and 20001
    When I ask to import my Tunebook from thesession.org
    And I submit thesession.org Tunebook "56194"
    And I confirm importing the Tunebook
    Then "The Kesh Jig" should have key "G" "major", type "jig", time signature 6/8, length 32, Last Practised "2026-12-01T10:00:00Z", and Confidence 2
    And "Cooley's" should still have Dots "custom dots"

  Scenario: Alternative flow A1 — Member not found or fetch fails
    Given I am signed in as "fiddler" with password "secret123"
    And thesession.org member 99999 fails to fetch
    When I ask to import my Tunebook from thesession.org
    And I submit thesession.org Tunebook "99999"
    Then I should be informed that the Tunebook could not be fetched from thesession.org

  Scenario: Alternative flow A2 — Cancel after preview
    Given I am signed in as "fiddler" with password "secret123"
    And the local thesession.org cache contains tune 10935 "The Kesh Jig" with 1 setting
    And thesession.org member 56194 has tunebook containing tunes 10935
    When I ask to import my Tunebook from thesession.org
    And I submit thesession.org Tunebook "56194"
    Then I should see that 1 tune was found to import
    When I cancel importing the Tunebook
    Then I should have an empty Tunebook
