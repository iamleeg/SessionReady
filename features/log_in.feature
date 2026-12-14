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

Feature: UC02 — Log In
  As an existing Musician
  I want to sign in to SessionReady
  So that I can access my own Tunebook

  Scenario: Basic flow — Musician with Tunes signs in and sees a Suggestion
    Given a Musician with username "fiddler" and password "secret123" exists with a Tune "The Kesh Jig" in their Tunebook
    And I am on the landing page
    When I ask to sign in
    And I sign in with username "fiddler" and password "secret123"
    Then I should be signed in as "fiddler"
    And I should see a Suggestion for "The Kesh Jig"
    When I navigate to my Tunebook
    Then my Tunebook should include "The Kesh Jig"

  Scenario: Alternative flow A1 — Invalid credentials
    Given a Musician with username "fiddler" and password "secret123" exists
    And I am on the landing page
    When I ask to sign in
    And I sign in with username "fiddler" and password "wrongpassword"
    Then I should be informed that sign-in failed
    And I should be asked for a username and password to sign in
    When I sign in with username "fiddler" and password "secret123"
    Then I should be signed in as "fiddler"
    And I should have an empty Tunebook

  Scenario: Alternative flow A2 — Empty Tunebook
    Given a Musician with username "fiddler" and password "secret123" exists
    And I am on the landing page
    When I ask to sign in
    And I sign in with username "fiddler" and password "secret123"
    Then I should be signed in as "fiddler"
    And I should have an empty Tunebook

  Scenario: Alternative flow A3 — Too many sign-in attempts
    Given a Musician with username "fiddler" and password "secret123" exists
    And I am on the landing page
    When I ask to sign in
    And I fail to sign in 10 times with username "fiddler" and password "wrongpassword"
    And I sign in with username "fiddler" and password "secret123"
    Then I should be informed that sign-in is temporarily unavailable
    And I should not be signed in
    When 3 minutes have passed
    And I ask to sign in
    And I sign in with username "fiddler" and password "secret123"
    Then I should be signed in as "fiddler"
