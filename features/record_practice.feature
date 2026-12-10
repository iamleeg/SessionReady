Feature: UC06 — Record Practice
  As a signed-in Musician
  I want to record that I have finished practicing the suggested Tune, optionally with a Confidence
  So that SessionReady updates Last Practiced and suggests another Tune

  Scenario: Basic flow — Record practice complete without supplying Confidence
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    And my Tunebook already contains a Tune titled "Cooley's"
    When I view the Suggested Tune
    And I record practice complete without a Confidence
    Then the previously suggested Tune should have Last Practiced recorded and Confidence unchanged
    And I should see a Suggestion for a different Tune

  Scenario: Basic flow — Recording practice without Confidence preserves existing Confidence
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains a Tune titled "The Kesh Jig" with Confidence 2
    When I view the Suggested Tune
    And I record practice complete without a Confidence
    Then "The Kesh Jig" should have Last Practiced recorded and Confidence 2

  Scenario: Alternative flow A1 — Record practice complete with Confidence
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook contains a Tune titled "The Kesh Jig" with Confidence 1
    And my Tunebook already contains a Tune titled "Cooley's"
    When I view the Suggested Tune
    And I record practice complete with Confidence 3
    Then the previously suggested Tune should have Last Practiced recorded and Confidence 3
    And I should see a Suggestion for a different Tune

  Scenario: Alternative flow A2 — No unsuggested Tunes remain
    Given I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Kesh Jig"
    And my Tunebook already contains a Tune titled "Cooley's"
    When I view the Suggested Tune
    And I record practice complete without a Confidence
    And I record practice complete without a Confidence
    Then I should see a Suggestion for either "The Kesh Jig" or "Cooley's"
