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

Feature: UC14 — Update Credentials
  As a signed-in Musician
  I want to change the credentials I use to sign in to SessionReady
  So that I can keep my account secure

  Scenario: Basic flow — Musician updates their credentials
    Given I am signed in as "fiddler" with password "oldsecret123"
    When I ask to update my credentials
    And I submit current password "oldsecret123", new password "newsecret456", and confirmation "newsecret456"
    Then I should be informed that my credentials were updated
    When I ask to sign out
    And I ask to sign in
    And I sign in with username "fiddler" and password "oldsecret123"
    Then I should be informed that sign-in failed
    When I sign in with username "fiddler" and password "newsecret456"
    Then I should be signed in as "fiddler"

  Scenario: Alternative flow A1 — Current credentials invalid
    Given I am signed in as "fiddler" with password "oldsecret123"
    When I ask to update my credentials
    And I submit current password "wrongpass", new password "newsecret456", and confirmation "newsecret456"
    Then I should be informed that my current password is invalid
    And I should be asked for my current password, new password, and confirmation
    When I submit current password "oldsecret123", new password "newsecret456", and confirmation "newsecret456"
    Then I should be informed that my credentials were updated

  Scenario: Alternative flow A2 — Cancel
    Given I am signed in as "fiddler" with password "oldsecret123"
    When I ask to update my credentials
    And I cancel updating my credentials
    When I ask to sign out
    And I ask to sign in
    And I sign in with username "fiddler" and password "oldsecret123"
    Then I should be signed in as "fiddler"

  Scenario: Alternative flow A3 — Mismatched new password confirmation
    Given I am signed in as "fiddler" with password "oldsecret123"
    When I ask to update my credentials
    And I submit current password "oldsecret123", new password "newsecret456", and confirmation "different789"
    Then I should be informed that the new password and confirmation do not match
    And I should be asked for my current password, new password, and confirmation
    When I submit current password "oldsecret123", new password "newsecret456", and confirmation "newsecret456"
    Then I should be informed that my credentials were updated
