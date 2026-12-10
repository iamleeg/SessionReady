Feature: UC07 — Skip Suggested Tune
  As a signed-in Musician
  I want to skip the currently suggested Tune without recording practice
  So that SessionReady suggests another Tune from my Tunebook

  Scenario: Basic flow — Musician skips a suggested Tune without recording practice
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    And my Tunebook already contains a Tune titled "Cooley's"
    When I view the Suggested Tune
    And I skip the suggested Tune
    Then the skipped Tune should have its Last Practiced and Confidence unchanged
    And I should see a Suggestion for a different Tune

  Scenario: Basic flow — Skipping preserves previously recorded Last Practiced and Confidence
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains a Tune titled "The Kesh Jig" practiced on "2026-12-01T10:00:00Z" with Confidence 2
    And my Tunebook contains a Tune titled "Cooley's" practiced on "2026-12-01T10:00:00Z" with Confidence 2
    When I view the Suggested Tune
    And I skip the suggested Tune
    Then the skipped Tune should have its Last Practiced and Confidence unchanged
    And I should see a Suggestion for a different Tune
