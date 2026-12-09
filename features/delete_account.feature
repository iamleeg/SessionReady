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
