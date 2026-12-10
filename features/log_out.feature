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

Feature: UC15 — Log Out
  As a signed-in Musician
  I want to sign out of SessionReady
  So that my SignIn ends and my Tunebook is no longer accessible until I sign in again

  Scenario: Basic flow — Signed-in Musician logs out
    Given I am signed in as "fiddler" with password "secret123"
    When I ask to sign out
    Then I should be on the default view offering registration or login
    And my Tunebook should no longer be accessible
