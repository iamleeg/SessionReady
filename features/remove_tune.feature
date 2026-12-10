Feature: UC11 — Remove Tune
  As a signed-in Musician
  I want to remove a Tune from my Tunebook
  So that I no longer see Tunes I don't want to practice

  Scenario: Basic flow — Musician confirms removing a Tune from their Tunebook
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains a Tune titled "The Kesh Jig" practiced on "2026-12-01T10:00:00Z" with Confidence 2
    And my Tunebook already contains a Tune titled "Cooley's"
    When I view my Tunebook
    And I ask to remove "The Kesh Jig" from my Tunebook
    Then I should be asked to confirm removing "The Kesh Jig"
    When I confirm removing the Tune
    Then my Tunebook should not include "The Kesh Jig"
    And my Tunebook should include "Cooley's"

  Scenario: Alternative flow A1 — Cancel
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    When I view my Tunebook
    And I ask to remove "The Kesh Jig" from my Tunebook
    Then I should be asked to confirm removing "The Kesh Jig"
    When I cancel removing the Tune
    Then my Tunebook should include "The Kesh Jig"
