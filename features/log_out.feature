Feature: UC15 — Log Out
  As a signed-in Musician
  I want to sign out of SessionReady
  So that my Context ends and my Tunebook is no longer accessible until I sign in again

  Scenario: Basic flow — Signed-in Musician logs out
    Given I am signed in as "fiddler" with password "secret123"
    When I ask to sign out
    Then I should be on the default view offering registration or login
    And my Tunebook should no longer be accessible
