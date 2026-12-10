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

Feature: UC12 — Delete Account
  As a signed-in Musician
  I want to delete my SessionReady account
  So that my Tunebook and credentials are no longer stored

  Scenario: Basic flow — Musician confirms account deletion
    Given I am signed in as "fiddler" with password "secret123"
    When I ask to delete my account
    Then I should be warned that my Tunebook will be lost
    When I confirm account deletion
    Then I should be on the default view offering registration or login
    When I ask to sign in
    And I sign in with username "fiddler" and password "secret123"
    Then I should be informed that sign-in failed

  Scenario: Alternative flow A1 — Musician cancels account deletion
    Given I am signed in as "fiddler" with password "secret123"
    When I ask to delete my account
    Then I should be warned that my Tunebook will be lost
    When I cancel account deletion
    Then I should be signed in as "fiddler"
    And I should have an empty Tunebook
    When I ask to sign out
    And I ask to sign in
    And I sign in with username "fiddler" and password "secret123"
    Then I should be signed in as "fiddler"
