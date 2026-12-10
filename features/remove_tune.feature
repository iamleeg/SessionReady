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

Feature: UC11 — Remove Tune
  As a signed-in Musician
  I want to remove a Tune from my Tunebook
  So that I no longer see Tunes I don't want to practise

  Scenario: Basic flow — Musician confirms removing a Tune from their Tunebook
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains a Tune titled "The Kesh Jig" practised on "2026-12-01T10:00:00Z" with Confidence 2
    And my Tunebook already contains a Tune titled "Cooley's"
    When I view my Tunebook
    And I ask to remove "The Kesh Jig" from my Tunebook
    Then I should be asked to confirm removing "The Kesh Jig"
    When I confirm removing the Tune
    Then my Tunebook should not include "The Kesh Jig"
    And my Tunebook should include "Cooley's"

  Scenario: Alternative flow A1 — Cancel
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    When I view my Tunebook
    And I ask to remove "The Kesh Jig" from my Tunebook
    Then I should be asked to confirm removing "The Kesh Jig"
    When I cancel removing the Tune
    Then my Tunebook should include "The Kesh Jig"
