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

Feature: UC03 — Add Tune to Tunebook
  As a signed-in Musician
  I want to add an individual Tune to my Tunebook
  So that I can track and practice it

  Scenario: Basic flow — Musician adds a Tune manually
    Given I am signed in as "fiddler" with password "secret123"
    When I ask to add a Tune to my Tunebook
    And I enter Tune details with Title "The Kesh Jig", Tonic "G", Mode "Major", Type "Jig", Length "32", and Dots "G3 GAB|ABA ABd|"
    Then my Tunebook should include "The Kesh Jig"
    And "The Kesh Jig" should have key "G" "major", type "jig", time signature 6/8, length 32, and no Last Practised or Confidence

  Scenario: Basic flow — Musician adds a Slip Jig with custom length
    Given I am signed in as "fiddler" with password "secret123"
    When I ask to add a Tune to my Tunebook
    And I enter Tune details with Title "The Butterfly", Tonic "E", Mode "Minor", Type "Slip Jig", and custom Length "24"
    Then my Tunebook should include "The Butterfly"
    And "The Butterfly" should have key "E" "minor", type "slip_jig", time signature 9/8, length 24, and no Last Practised or Confidence

  Scenario: Alternative flow A3 — Duplicate Title
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    When I ask to add a Tune to my Tunebook
    And I enter a Tune with Title "The Kesh Jig"
    Then I should be informed that a Tune with that Title already exists
    And I should be asked to enter Tune details
    When I enter a Tune with Title "The Kesh Jig (D)"
    Then my Tunebook should include "The Kesh Jig"
    And my Tunebook should include "The Kesh Jig (D)"

  Scenario: Alternative flow A5 — Cancel
    Given I am signed in as "fiddler" with password "secret123"
    When I ask to add a Tune to my Tunebook
    And I cancel adding the Tune
    Then I should have an empty Tunebook

  Scenario: Alternative flow A2 — Tune added from ABC Notation
    Given I am signed in as "fiddler" with password "secret123"
    When I ask to add a Tune to my Tunebook
    And I submit ABC Notation:
      """
      X:1
      T:Cooley's
      R:reel
      M:4/4
      L:1/8
      K:Edor
      |:D2|EBBA B2 EB|B2 AB dBAG|FDAD BDAD|FDAD dAFD|
      EBBA B2 EB|B2 AB defg|afec dBAF|DEFD E2:|
      |:gf|eB B2 efge|eB B2 gedB|A2 FA DAFA|A2 FA defg|
      eB B2 eBgB|eB B2 defg|afec dBAF|DEFD E2:|
      """
    Then my Tunebook should include "Cooley's"
    And "Cooley's" should have key "E" "dorian", type "reel", time signature 4/4, length 32, and no Last Practised or Confidence

  Scenario: Alternative flow A2 + A3 — ABC Notation with duplicate Title
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "Cooley's"
    When I ask to add a Tune to my Tunebook
    And I submit ABC Notation:
      """
      X:1
      T:Cooley's
      R:reel
      M:4/4
      K:Edor
      |:EBBA B2 EB|B2 AB dBAG|FDAD BDAD|FDAD dAFD:|
      """
    Then I should be informed that a Tune with that Title already exists
    And I should be asked to enter Tune details
    When I enter a Tune with Title "Cooley's (Set 2)"
    Then my Tunebook should include "Cooley's"
    And my Tunebook should include "Cooley's (Set 2)"

  Scenario: Alternative flow A4 — ABC cannot be parsed
    Given I am signed in as "fiddler" with password "secret123"
    When I ask to add a Tune to my Tunebook
    And I submit ABC Notation:
      """
      not valid abc at all
      """
    Then I should be informed that the ABC Notation could not be parsed
    And I should be asked to enter Tune details
    When I enter a Tune with Title "Manual Fallback Tune"
    Then my Tunebook should include "Manual Fallback Tune"
