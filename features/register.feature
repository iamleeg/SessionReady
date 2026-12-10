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

Feature: UC01 — Register
  As a new Musician
  I want to create a SessionReady account
  So that I can have my own Tunebook

  Scenario: Basic flow — Musician creates a new account
    Given I am on the landing page
    When I ask to create an account
    And I provide username "fiddler", password "secret123", and confirmation "secret123"
    Then I should be signed in as "fiddler"
    And I should have an empty Tunebook

  Scenario: Alternative flow A1 — Username already taken
    Given a Musician with username "fiddler" already exists
    And I am on the landing page
    When I ask to create an account
    And I provide username "fiddler", password "othersecret", and confirmation "othersecret"
    Then I should be informed that the username is already taken
    And I should be asked for a username, password, and confirmation
    When I provide username "piper", password "othersecret", and confirmation "othersecret"
    Then I should be signed in as "piper"
    And I should have an empty Tunebook

  Scenario: Alternative flow A2 — Missing input
    Given I am on the landing page
    When I ask to create an account
    And I provide username "", password "", and confirmation ""
    Then I should be informed that a username and password are required
    And I should be asked for a username, password, and confirmation
    When I provide username "fluter", password "secret123", and confirmation "secret123"
    Then I should be signed in as "fluter"
    And I should have an empty Tunebook

  Scenario: Alternative flow A3 — Password confirmation mismatch
    Given I am on the landing page
    When I ask to create an account
    And I provide username "banjo", password "secret123", and confirmation "wrong123"
    Then I should be informed that the password and confirmation do not match
    And I should be asked for a username, password, and confirmation
    When I provide username "banjo", password "secret123", and confirmation "secret123"
    Then I should be signed in as "banjo"
    And I should have an empty Tunebook
