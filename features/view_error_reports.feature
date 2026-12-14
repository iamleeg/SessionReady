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

Feature: UC18 — View Error Reports
  As an Administrator
  I want to see how often SessionReady has encountered Errors, week by week and in each use case,
  and read the detailed Error Reports of recent ones
  So that I can find and diagnose faults that Musicians run into

  # Weeks run from 00:00 UTC on Sunday (R4). In every scenario it is Wednesday 16 December 2026, so the
  # current week starts on Sunday 13 December and the previous week on Sunday 6 December.

  Background:
    Given it is "2026-12-16 12:00" UTC
    And a Musician with username "fiddler" and password "secret123" exists with a Tune "The Kesh Jig" in their Tunebook

  Scenario: Basic flow — Administrator reads the Error Report of an Error in a use case
    Given viewing a Tunebook failed unexpectedly with "Tunebook store unreadable" for "fiddler" at "2026-12-15 09:30" UTC
    And SessionReady recorded 2 Errors in "UC13" at step 3 at "2026-12-08 10:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see Errors
    Then I should see a weekly histogram of Errors:
      | week starting | Errors |
      | 2026-12-06    | 2      |
      | 2026-12-13    | 1      |
    And I should see the Errors in each use case:
      | use case     | Errors | most recent      |
      | UC09         | 1      | 2026-12-15 09:30 |
      | UC13         | 2      | 2026-12-08 10:00 |
      | UC01         | 0      |                  |
      | Unattributed | 0      |                  |
    When I choose the use case "UC09"
    Then I should see these Error Reports, newest first:
      | occurred at      | step         | summary                                 |
      | 2026-12-15 09:30 | UC09 step 1  | RuntimeError: Tunebook store unreadable |
    When I choose the Error Report from "2026-12-15 09:30"
    Then I should see the full Error Report:
      | occurred at | 2026-12-15 09:30          |
      | use case    | UC09                      |
      | step        | UC09 step 1               |
      | description | Tunebook store unreadable |
    And the Error Report should show where in SessionReady the Error occurred
    When I return to the list of Error Reports
    Then I should see 1 Error Report
    When I return to the Errors in each use case
    Then I should see a weekly histogram of Errors:
      | week starting | Errors |
      | 2026-12-06    | 2      |
      | 2026-12-13    | 1      |

  Scenario: A1 — No Errors
    Given I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see Errors
    Then I should see a weekly histogram of Errors:
      | week starting | Errors |
      | 2026-12-13    | 0      |
    And I should see every use case with no Errors
    And I should be told that there are no Error Reports to see

  Scenario: A2 — No recent Errors in the chosen use case
    Given SessionReady recorded 1 Error in "UC13" at step 3 at "2026-11-25 10:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see Errors
    And I choose the use case "UC13"
    Then I should be told that there are no Error Reports for that use case
    And I should see the Errors in each use case:
      | use case | Errors | most recent      |
      | UC13     | 1      | 2026-11-25 10:00 |

  # Rendered as a not-found page, as in production, rather than raised into the step.
  @allow-rescue
  Scenario: R1 — An outcome a use case handles, or a page that does not exist, is not an Error
    Given "fiddler" has tried to sign in with password "wrongpassword"
    And someone has asked for a page that does not exist
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see Errors
    Then I should see every use case with no Errors

  Scenario: R2, R9 — An Error in an included use case is counted against it, at the step where it happened
    Given the local thesession.org cache cannot be read
    And adding a Tune from thesession.org URL "https://thesession.org/tunes/1" failed unexpectedly for "fiddler" at "2026-12-15 11:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see Errors
    Then I should see the Errors in each use case:
      | use case | Errors | most recent      |
      | UC13     | 1      | 2026-12-15 11:00 |
      | UC03     | 0      |                  |
    When I choose the use case "UC13"
    Then I should see these Error Reports, newest first:
      | occurred at      | step        | summary                                       |
      | 2026-12-15 11:00 | UC13 step 3 | RuntimeError: thesession.org cache unreadable |

  Scenario: R3 — An Error in background work is counted against the use case that started it
    Given the background import of thesession.org member 1's Tunebook for "fiddler" failed unexpectedly with "Tunebook store unreadable" at "2026-12-15 13:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see Errors
    And I choose the use case "UC04"
    Then I should see these Error Reports, newest first:
      | occurred at      | step        | summary                                 |
      | 2026-12-15 13:00 | UC04 step 5 | RuntimeError: Tunebook store unreadable |

  Scenario: R4 — A week starts at 00:00 UTC on Sunday
    Given SessionReady recorded 1 Error in "UC09" at step 1 at "2026-12-12 23:59" UTC
    And SessionReady recorded 1 Error in "UC09" at step 1 at "2026-12-13 00:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see Errors
    Then I should see a weekly histogram of Errors:
      | week starting | Errors |
      | 2026-12-06    | 1      |
      | 2026-12-13    | 1      |

  Scenario: R5 — Every week since the first Error has a bar, including weeks with no Errors
    Given SessionReady recorded 3 Errors in "UC05" at step 1 at "2026-11-24 08:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see Errors
    Then I should see a weekly histogram of Errors:
      | week starting | Errors |
      | 2026-11-22    | 3      |
      | 2026-11-29    | 0      |
      | 2026-12-06    | 0      |
      | 2026-12-13    | 0      |

  Scenario: R6 — Only recent Error Reports are kept, but every Error is counted
    Given SessionReady recorded 1 Error in "UC06" at step 1 at "2026-11-20 10:00" UTC
    And SessionReady recorded 1 Error in "UC06" at step 1 at "2026-12-07 10:00" UTC
    And Error Reports from before the previous week have been discarded
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see Errors
    Then I should see the Errors in each use case:
      | use case | Errors | most recent      |
      | UC06     | 2      | 2026-12-07 10:00 |
    When I choose the use case "UC06"
    Then I should see these Error Reports, newest first:
      | occurred at      | step        | summary                                  |
      | 2026-12-07 10:00 | UC06 step 1 | RuntimeError: recorded at 2026-12-07 10:00 |

  Scenario: R7 — An Error Report never contains credentials, nor what a Musician typed into a credentials field
    Given updating credentials failed unexpectedly for "fiddler" changing password "secret123" to "newsecret456" at "2026-12-15 10:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see Errors
    And I choose the use case "UC14"
    And I choose the Error Report from "2026-12-15 10:00"
    Then I should see the full Error Report:
      | use case | UC14        |
      | step     | UC14 step 3 |
    And the Error Report should not contain "secret123" or "newsecret456"
    And the Error Report should not contain any stored credentials

  Scenario: R8 — Looking at Errors does not change them
    Given SessionReady recorded 1 Error in "UC09" at step 1 at "2026-12-14 10:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see Errors
    And I choose the use case "UC09"
    And I choose the Error Report from "2026-12-14 10:00"
    And I return to the Errors in each use case
    Then I should see the Errors in each use case:
      | use case | Errors | most recent      |
      | UC09     | 1      | 2026-12-14 10:00 |
    When I choose the use case "UC09"
    Then I should see 1 Error Report

  Scenario: R10 — An Error outside every use case is Unattributed and has no step
    Given changing the dots display preference failed unexpectedly with "profile store unreadable" for "fiddler" at "2026-12-15 16:00" UTC
    And I am signed in as the Administrator "admin" with password "adminsecret1"
    When I ask to see Errors
    Then I should see the Errors in each use case:
      | use case     | Errors | most recent      |
      | Unattributed | 1      | 2026-12-15 16:00 |
    When I choose the use case "Unattributed"
    Then I should see these Error Reports, newest first:
      | occurred at      | step | summary                                |
      | 2026-12-15 16:00 |      | RuntimeError: profile store unreadable |

  Scenario: A Musician who is not an Administrator cannot see Errors
    Given I am signed in as "fiddle_learner" with password "secret123"
    When I go directly to the Errors
    Then I should not see any Errors
