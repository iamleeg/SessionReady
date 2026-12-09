Feature: UC05 — View Suggested Tune
  As a signed-in Musician
  I want SessionReady to suggest a Tune from my Tunebook
  So that I can practice without looking at the Dots unless I ask for them

  Scenario: Basic flow — Displays Title, Key Signature, and Type/Time signature, and hides Dots
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains "The Kesh Jig" in "G" "major", type "jig", time signature 6/8, with Dots "G3 GAB|ABA ABd|"
    When I view the Suggested Tune
    Then I should see a Suggestion for "The Kesh Jig"
    And the Suggestion should display key "G Major" and meter "Jig (6/8)"
    And the Suggestion should not display the Dots "G3 GAB|ABA ABd|"

  Scenario: Basic flow — Omits unknown optional metadata cleanly
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "Mystery Reel"
    When I view the Suggested Tune
    Then I should see a Suggestion for "Mystery Reel"

  Scenario: Basic flow — Avoids already-suggested Tunes in the current SignIn until all have been suggested
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    And my Tunebook already contains a Tune titled "Cooley's"
    When I view the Suggested Tune twice
    Then I should have been suggested both "The Kesh Jig" and "Cooley's"
    When I view the Suggested Tune
    Then I should see a Suggestion for either "The Kesh Jig" or "Cooley's"

  Scenario: Alternative flow A1 — Empty Tunebook
    Given I am signed in as "fiddler" with password "secret123"
    When I view the Suggested Tune
    Then I should be invited to add Tunes or import from thesession.org

  Scenario: Default view — Visiting the root path while signed in shows the Suggested Tune
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    When I visit the root page
    Then I should see a Suggestion for "The Kesh Jig"

  Scenario: Default view — Visiting the root path with an empty Tunebook shows the Tunebook
    Given I am signed in as "fiddler" with password "secret123"
    When I visit the root page
    Then I should have an empty Tunebook
