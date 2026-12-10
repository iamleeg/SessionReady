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

Feature: UC10 — Update Tune
  As a signed-in Musician
  I want to edit an existing Tune in my Tunebook
  So that I can correct metadata, update ABC Notation, or remove ABC Notation while keeping practice history

  Scenario: Basic flow — Update Tune metadata manually while preserving Last Practised and Confidence
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains a Tune titled "The Kesh Jig" practised on "2026-12-01T10:00:00Z" with Confidence 2
    When I view my Tunebook
    And I ask to edit "The Kesh Jig"
    And I update the Tune details with Title "Kesh Jig (G)", Tonic "G", Mode "Major", Type "Jig", Length "32"
    Then my Tunebook should include "Kesh Jig (G)"
    And "Kesh Jig (G)" should have key "G" "major", type "jig", time signature 6/8, length 32, Last Practised "2026-12-01T10:00:00Z", and Confidence 2

  Scenario: Basic flow — Providing ABC Notation re-derives metadata and overrides manual fields
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains a Tune titled "Cooley's" practised on "2026-12-01T10:00:00Z" with Confidence 1
    When I view my Tunebook
    And I ask to edit "Cooley's"
    And I update the Tune with ABC Notation:
      """
      X:1
      T:Cooley's
      R:reel
      M:4/4
      K:Edor
      |:D2|EBBA B2EB|B2AB dBAG|FDAD BDAD|FDAD dAFD|
      EBBA B2EB|B2AB defg|afec dBAF|DEFD E2:|
      |:gf|eB~B2 eBgf|eB~B2 gedB|A2FA DAFA|A2FA defg|
      eB~B2 eBgf|eB~B2 defg|afec dBAF|DEFD E2:|
      """
    Then "Cooley's" should have key "E" "dorian", type "reel", time signature 4/4, length 32, Last Practised "2026-12-01T10:00:00Z", and Confidence 1

  Scenario: Alternative flow A1 — Duplicate Title
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    And my Tunebook already contains a Tune titled "Cooley's"
    When I view my Tunebook
    And I ask to edit "The Kesh Jig"
    And I update the Tune Title to "Cooley's"
    Then I should be informed that a Tune with that Title already exists
    When I update the Tune Title to "The Kesh Jig (G)"
    Then my Tunebook should include "The Kesh Jig (G)"
    And my Tunebook should include "Cooley's"

  Scenario: Alternative flow A2 — Malformed ABC Notation
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    When I view my Tunebook
    And I ask to edit "The Kesh Jig"
    And I update the Tune with ABC Notation:
      """
      this is not valid abc
      """
    Then I should be informed that the ABC Notation could not be parsed
    And "The Kesh Jig" should have no Dots

  Scenario: Alternative flow A3 — Removing ABC Notation keeps existing metadata
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains a full Tune "The Kesh Jig" in "G" "major", type "jig", time signature 6/8, length 32, Dots "X:1\nT:The Kesh Jig\nM:6/8\nK:Gmaj\n|:G3 GAB|ABA ABd:|", practised on "2026-12-09T18:30:00Z", Confidence 2
    When I view my Tunebook
    And I ask to edit "The Kesh Jig"
    And I clear the ABC Notation and save
    Then "The Kesh Jig" should have key "G" "major", type "jig", time signature 6/8, length 32, Last Practised "2026-12-09T18:30:00Z", and Confidence 2
    And "The Kesh Jig" should have no Dots

  Scenario: Alternative flow A4 — Cancel
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    When I view my Tunebook
    And I ask to edit "The Kesh Jig"
    And I cancel editing the Tune
    Then my Tunebook should include "The Kesh Jig"
