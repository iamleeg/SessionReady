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

Feature: UC07 — Skip Suggested Tune
  As a signed-in Musician
  I want to skip the currently suggested Tune without recording practice
  So that SessionReady suggests another Tune from my Tunebook

  Scenario: Basic flow — Musician skips a suggested Tune without recording practice
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    And my Tunebook already contains a Tune titled "Cooley's"
    When I view the Suggested Tune
    And I skip the suggested Tune
    Then the skipped Tune should have its Last Practised and Confidence unchanged
    And I should see a Suggestion for a different Tune

  Scenario: Basic flow — Skipping preserves previously recorded Last Practised and Confidence
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains a Tune titled "The Kesh Jig" practised on "2026-12-01T10:00:00Z" with Confidence 2
    And my Tunebook contains a Tune titled "Cooley's" practised on "2026-12-01T10:00:00Z" with Confidence 2
    When I view the Suggested Tune
    And I skip the suggested Tune
    Then the skipped Tune should have its Last Practised and Confidence unchanged
    And I should see a Suggestion for a different Tune
