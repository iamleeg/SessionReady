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

Feature: UC08 — Disclose Dots
  As a signed-in Musician
  I want to optionally reveal the first four bars and then the whole score of a suggested Tune
  So that I can jog my memory without permanently showing the Dots

  Scenario: Basic flow — Reveal first four bars, then reveal the whole score
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains "The Kesh Jig" in "G" "major", type "jig", time signature 6/8, with Dots "G3 GAB|ABA ABd|edd gdd|edB dBA|G3 GAB|ABA ABd|edd gdB|AGF G3|"
    When I view the Suggested Tune
    Then the Suggestion should not display the Dots "G3 GAB|ABA ABd|"
    When I ask to see the Dots
    Then I should see the first four bars "G3 GAB|ABA ABd|edd gdd|edB dBA|"
    And I should not yet see the rest of the Dots "edd gdB|AGF G3|"
    When I ask to see the rest of the Dots
    Then I should see the full Dots including "edd gdB|AGF G3|"
    When I ask to hide the Dots
    Then no Dots should be disclosed on the new Suggestion
    And I should see a Suggestion for "The Kesh Jig"

  Scenario: Alternative flow A1 — Stop after four bars
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains "The Kesh Jig" in "G" "major", type "jig", time signature 6/8, with Dots "G3 GAB|ABA ABd|edd gdd|edB dBA|G3 GAB|ABA ABd|edd gdB|AGF G3|"
    When I view the Suggested Tune
    And I ask to see the Dots
    Then I should see the first four bars "G3 GAB|ABA ABd|edd gdd|edB dBA|"
    And I should not yet see the rest of the Dots "edd gdB|AGF G3|"
    When I record practice complete without a Confidence
    Then "The Kesh Jig" should have Last Practised recorded

  Scenario: One-off reveal — Disclosing Dots is not remembered for the next Suggestion
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains "The Kesh Jig" in "G" "major", type "jig", time signature 6/8, with Dots "G3 GAB|ABA ABd|edd gdd|edB dBA|G3 GAB|ABA ABd|edd gdB|AGF G3|"
    And my Tunebook contains "Cooley's" in "E" "dorian", type "reel", time signature 4/4, with Dots "EBBA B2EB|B2AB dBAG|FDAD BDAD|FDAD dAFD|EBBA B2EB|B2AB defg|afec dBAF|DEFD E4|"
    When I view the Suggested Tune
    And I ask to see the Dots
    Then I should see disclosed Dots for the suggested Tune
    When I skip the suggested Tune
    Then no Dots should be disclosed on the new Suggestion

  Scenario: Precondition — Show Dots is not offered when the suggested Tune has no ABC Notation
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "Mystery Reel"
    When I view the Suggested Tune
    Then I should not be offered to see the Dots
