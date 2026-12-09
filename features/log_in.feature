Feature: UC02 — Log In
  As an existing Musician
  I want to sign in to SessionReady
  So that I can access my own Tunebook

  Scenario: Basic flow — Musician with Tunes signs in and sees a Suggestion
    Given a Musician with username "fiddler" and password "secret123" exists with a Tune "The Kesh Jig" in their Tunebook
    And I am on the landing page
    When I ask to sign in
    And I sign in with username "fiddler" and password "secret123"
    Then I should be signed in as "fiddler"
    And I should see a Suggestion for "The Kesh Jig"
    When I navigate to my Tunebook
    Then my Tunebook should include "The Kesh Jig"

  Scenario: Alternative flow A1 — Invalid credentials
    Given a Musician with username "fiddler" and password "secret123" exists
    And I am on the landing page
    When I ask to sign in
    And I sign in with username "fiddler" and password "wrongpassword"
    Then I should be informed that sign-in failed
    And I should be asked for a username and password to sign in
    When I sign in with username "fiddler" and password "secret123"
    Then I should be signed in as "fiddler"
    And I should have an empty Tunebook

  Scenario: Alternative flow A2 — Empty Tunebook
    Given a Musician with username "fiddler" and password "secret123" exists
    And I am on the landing page
    When I ask to sign in
    And I sign in with username "fiddler" and password "secret123"
    Then I should be signed in as "fiddler"
    And I should have an empty Tunebook
