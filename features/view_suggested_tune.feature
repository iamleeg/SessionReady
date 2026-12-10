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

Feature: UC05 — View Suggested Tune
  As a signed-in Musician
  I want SessionReady to suggest a Tune from my Tunebook
  So that I can practise without looking at the Dots unless I ask for them

  Scenario: Basic flow — Displays Title, Key Signature, and Type/Time signature, and hides Dots
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains "The Kesh Jig" in "G" "major", type "jig", time signature 6/8, with Dots "G3 GAB|ABA ABd|"
    When I view the Suggested Tune
    Then I should see a Suggestion for "The Kesh Jig"
    And the Suggestion should display key "G Major" and meter "Jig (6/8)"
    And the Suggestion should not display the Dots "G3 GAB|ABA ABd|"

  Scenario: Basic flow — Omits unknown optional metadata cleanly
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "Mystery Reel"
    When I view the Suggested Tune
    Then I should see a Suggestion for "Mystery Reel"

  Scenario: Basic flow — Avoids already-suggested Tunes in the current SignIn until all have been suggested
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    And my Tunebook already contains a Tune titled "Cooley's"
    When I view the Suggested Tune twice
    Then I should have been suggested both "The Kesh Jig" and "Cooley's"
    When I view the Suggested Tune
    Then I should see a Suggestion for either "The Kesh Jig" or "Cooley's"

  Scenario: Alternative flow A1 — Empty Tunebook
    Given I am signed in as "fiddler" with password "secret123"
    When I view the Suggested Tune
    Then I should be invited to add Tunes or import from thesession.org

  Scenario: Default view — Visiting the root path while signed in shows the Suggested Tune
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    When I visit the root page
    Then I should see a Suggestion for "The Kesh Jig"

  Scenario: Default view — Visiting the root path with an empty Tunebook shows the Tunebook
    Given I am signed in as "fiddler" with password "secret123"
    When I visit the root page
    Then I should have an empty Tunebook
