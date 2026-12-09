Feature: UC03 — Add Tune to Tunebook
  As a signed-in Musician
  I want to add an individual Tune to my Tunebook
  So that I can track and practice it

  Scenario: Basic flow — Musician adds a Tune manually
    Given I am signed in as "fiddler" with password "secret123"
    When I ask to add a Tune to my Tunebook
    And I enter Tune details with Title "The Kesh Jig", Tonic "G", Mode "Major", Type "Jig", Length "32", and Dots "G3 GAB|ABA ABd|"
    Then my Tunebook should include "The Kesh Jig"
    And "The Kesh Jig" should have key "G" "major", type "jig", time signature 6/8, length 32, and no Last Practiced or Confidence

  Scenario: Basic flow — Musician adds a Slip Jig with custom length
    Given I am signed in as "fiddler" with password "secret123"
    When I ask to add a Tune to my Tunebook
    And I enter Tune details with Title "The Butterfly", Tonic "E", Mode "Minor", Type "Slip Jig", and custom Length "24"
    Then my Tunebook should include "The Butterfly"
    And "The Butterfly" should have key "E" "minor", type "slip_jig", time signature 9/8, length 24, and no Last Practiced or Confidence

  Scenario: Alternative flow A3 — Duplicate Title
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    When I ask to add a Tune to my Tunebook
    And I enter a Tune with Title "The Kesh Jig"
    Then I should be informed that a Tune with that Title already exists
    And I should be asked to enter Tune details
    When I enter a Tune with Title "The Kesh Jig (D)"
    Then my Tunebook should include "The Kesh Jig"
    And my Tunebook should include "The Kesh Jig (D)"

  Scenario: Alternative flow A5 — Cancel
    Given I am signed in as "fiddler" with password "secret123"
    When I ask to add a Tune to my Tunebook
    And I cancel adding the Tune
    Then I should have an empty Tunebook
