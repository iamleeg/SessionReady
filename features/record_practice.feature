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

Feature: UC06 — Record Practice
  As a signed-in Musician
  I want to record that I have finished practising the suggested Tune, optionally with a Confidence
  So that SessionReady updates Last Practised and suggests another Tune

  Scenario: Basic flow — Record practice complete without supplying Confidence
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    And my Tunebook already contains a Tune titled "Cooley's"
    When I view the Suggested Tune
    And I record practice complete without a Confidence
    Then the previously suggested Tune should have Last Practised recorded and Confidence unchanged
    And I should see a Suggestion for a different Tune

  Scenario: Basic flow — Recording practice without Confidence preserves existing Confidence
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains a Tune titled "The Kesh Jig" with Confidence 2
    When I view the Suggested Tune
    And I record practice complete without a Confidence
    Then "The Kesh Jig" should have Last Practised recorded and Confidence 2

  Scenario: Alternative flow A1 — Record practice complete with Confidence
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains a Tune titled "The Kesh Jig" with Confidence 1
    And my Tunebook already contains a Tune titled "Cooley's"
    When I view the Suggested Tune
    And I record practice complete with Confidence 3
    Then the previously suggested Tune should have Last Practised recorded and Confidence 3
    And I should see a Suggestion for a different Tune

  Scenario: Alternative flow A2 — No unsuggested Tunes remain
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    And my Tunebook already contains a Tune titled "Cooley's"
    When I view the Suggested Tune
    And I record practice complete without a Confidence
    And I record practice complete without a Confidence
    Then I should see a Suggestion for either "The Kesh Jig" or "Cooley's"
