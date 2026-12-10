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

Feature: UC16 — Change Shortcut Preference
  As a signed-in Musician
  I want to choose whether SessionReady responds to Shortcuts
  So that I don't act on a Suggestion by accident

  @javascript
  Scenario: Basic flow — Musician disables Shortcuts
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains "The Kesh Jig" in "G" "major", type "jig", time signature 6/8, with Dots "G3 GAB|ABA ABd|"
    And my Tunebook contains "Cooley's" in "E" "dorian", type "reel", time signature 4/4, with Dots "EBBA B2EB|B2AB dBAG|"
    When I ask to see my Profile
    Then I should see that Shortcuts are enabled
    When I ask to disable Shortcuts
    Then I should be informed that Shortcuts are disabled
    And I should see that Shortcuts are disabled
    When I view the Suggested Tune
    Then I should not see any Shortcut hints
    And pressing any of the keys "s", "d", "1", "2", "3" or Space should do nothing

  @javascript
  Scenario: Alternative flow A1 — Enable Shortcuts
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    And my Tunebook already contains a Tune titled "Cooley's"
    And I have disabled Shortcuts
    When I ask to see my Profile
    Then I should see that Shortcuts are disabled
    When I ask to enable Shortcuts
    Then I should be informed that Shortcuts are enabled
    And I should see that Shortcuts are enabled
    When I view the Suggested Tune
    Then I should see Shortcut hints
    And pressing the key "s" should skip the suggested Tune

  Scenario: Alternative flow A2 — Cancel
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    When I ask to see my Profile
    And I view the Suggested Tune
    Then I should see Shortcut hints
    When I ask to see my Profile
    Then I should see that Shortcuts are enabled

  Scenario: Rule R1 — Shortcuts are enabled for a newly registered Musician
    Given I am signed in as "fiddler" with password "secret123"
    When I ask to see my Profile
    Then I should see that Shortcuts are enabled

  Scenario: Rule R2 — The preference lasts from one SignIn to the next and doesn't affect any other Musician
    Given a Musician with username "piper" and password "secret456" exists
    And I am signed in as "fiddler" with password "secret123"
    And I have disabled Shortcuts
    When I ask to sign out
    And I ask to sign in
    And I sign in with username "piper" and password "secret456"
    And I ask to see my Profile
    Then I should see that Shortcuts are enabled
    When I ask to sign out
    And I ask to sign in
    And I sign in with username "fiddler" and password "secret123"
    And I ask to see my Profile
    Then I should see that Shortcuts are disabled

  Scenario: Rule R3 — The preference applies to every Shortcut
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains "The Kesh Jig" in "G" "major", type "jig", time signature 6/8, with Dots "G3 GAB|ABA ABd|"
    And my Tunebook already contains a Tune titled "Cooley's"
    And I have disabled Shortcuts
    When I view the Suggested Tune
    Then I should not see any Shortcut hints

  @javascript
  Scenario: Rule R4 — On-screen controls work from the keyboard while Shortcuts are disabled
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains "The Kesh Jig" in "G" "major", type "jig", time signature 6/8, with Dots "G3 GAB|ABA ABd|"
    And I have disabled Shortcuts
    When I view the Suggested Tune
    Then I should be offered on-screen controls to see the Dots and record practice
    When I move the keyboard focus to "Show Dots" and press Enter
    Then I should see the Dots as sheet music
    When I move the keyboard focus to "Record Practice Complete" and press Space
    Then "The Kesh Jig" should have Last Practised recorded

  Scenario: Rule R5 — Each preference is independent of the others
    Given I am signed in as "fiddler" with password "secret123"
    When I ask to see my Profile
    And I choose to have Dots displayed as "ABC Notation"
    And I ask to disable Shortcuts
    Then I should see that Dots are displayed as "ABC Notation"
    When I choose to have Dots displayed as "Sheet Music"
    Then I should see that Shortcuts are disabled
