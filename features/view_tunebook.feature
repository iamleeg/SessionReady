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

Feature: UC09 — View Tunebook
  As a signed-in Musician
  I want to view my whole Tunebook with every Tune's metadata and practice history
  So that I can review and manage my repertoire

  Scenario: Basic flow — Displays all Tunes with metadata, Dots, Last Practised, and Confidence
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains a full Tune "The Kesh Jig" in "G" "major", type "jig", time signature 6/8, length 32, Dots "G3 GAB|ABA ABd|", practised on "2026-12-09T18:30:00Z", Confidence 2
    And my Tunebook already contains a Tune titled "Mystery Reel"
    When I view my Tunebook
    Then the Tunebook row for "The Kesh Jig" should show key "G Major", meter "Jig (6/8)", length "32", Dots "G3 GAB|ABA ABd|", Last Practised "2026-12-09", and Confidence "2"
    And the Tunebook row for "Mystery Reel" should have an empty Last Practised and no Confidence

  Scenario: Alternative flow A1 — Empty Tunebook
    Given I am signed in as "fiddler" with password "secret123"
    When I view my Tunebook
    Then the empty Tunebook should invite me to add Tunes or import from thesession.org

  Scenario: Sorting — Defaults to Last Practised and allows sorting by other columns
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains a Tune titled "Zebra Reel" practised on "2026-12-09T10:00:00Z" with Confidence 3
    And my Tunebook contains a Tune titled "Apple Jig" practised on "2026-12-01T10:00:00Z" with Confidence 1
    And my Tunebook already contains a Tune titled "Never Practised Polka"
    When I view my Tunebook
    Then the Tunebook should list Tunes in order: "Never Practised Polka", "Apple Jig", "Zebra Reel"
    When I sort the Tunebook by "Title"
    Then the Tunebook should list Tunes in order: "Apple Jig", "Never Practised Polka", "Zebra Reel"
    When I sort the Tunebook by "Title"
    Then the Tunebook should list Tunes in order: "Zebra Reel", "Never Practised Polka", "Apple Jig"

  Scenario: Pagination — Displays 100 Tunes per page with Previous and Next navigation
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains 105 Tunes
    When I view my Tunebook
    Then I should see 100 Tunes on page 1 of 2
    When I go to the next page of my Tunebook
    Then I should see 5 Tunes on page 2 of 2
