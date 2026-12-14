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

Feature: UC17 — View Musician Count
  As an Administrator
  I want to see how many Musicians are registered with SessionReady
  So that I understand how widely it is used

  Background:
    Given a Musician with username "fiddler" and password "secret123" exists with a Tune "The Kesh Jig" in their Tunebook
    And a Musician with username "piper" and password "secret123" exists

  Scenario: Basic flow — Administrator sees the total number of registered Musicians
    Given I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see the number of registered Musicians
    Then I should see that 3 Musicians are registered
    And I should not see any individual Musician's details

  Scenario: R1 — A Musician who has deleted their account is not counted
    Given I am signed in as the Administrator "admin" with password "adminsecret1"
    And the Musician "piper" with password "secret123" has deleted their account
    When I ask to see the number of registered Musicians
    Then I should see that 2 Musicians are registered

  Scenario: R2 — The count is current when the Administrator asks for it
    Given I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see the number of registered Musicians
    Then I should see that 3 Musicians are registered
    When a Musician registers with username "concertina" and password "secret123"
    And I ask to see the number of registered Musicians
    Then I should see that 4 Musicians are registered

  Scenario: A Musician who is not an Administrator cannot see the Administration UI
    Given I am signed in as "fiddle_learner" with password "secret123"
    Then I should not be offered the Administration UI
    When I go directly to the Administration UI
    Then I should not see the number of registered Musicians
