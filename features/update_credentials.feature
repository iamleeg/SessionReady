Feature: UC14 — Update Credentials
  As a signed-in Musician
  I want to change the credentials I use to sign in to SessionReady
  So that I can keep my account secure

  Scenario: Basic flow — Musician updates their credentials
    Given I am signed in as "fiddler" with password "oldsecret123"
    When I ask to update my credentials
    And I submit current password "oldsecret123", new password "newsecret456", and confirmation "newsecret456"
    Then I should be informed that my credentials were updated
    When I ask to sign out
    And I ask to sign in
    And I sign in with username "fiddler" and password "oldsecret123"
    Then I should be informed that sign-in failed
    When I sign in with username "fiddler" and password "newsecret456"
    Then I should be signed in as "fiddler"

  Scenario: Alternative flow A1 — Current credentials invalid
    Given I am signed in as "fiddler" with password "oldsecret123"
    When I ask to update my credentials
    And I submit current password "wrongpass", new password "newsecret456", and confirmation "newsecret456"
    Then I should be informed that my current password is invalid
    And I should be asked for my current password, new password, and confirmation
    When I submit current password "oldsecret123", new password "newsecret456", and confirmation "newsecret456"
    Then I should be informed that my credentials were updated

  Scenario: Alternative flow A2 — Cancel
    Given I am signed in as "fiddler" with password "oldsecret123"
    When I ask to update my credentials
    And I cancel updating my credentials
    When I ask to sign out
    And I ask to sign in
    And I sign in with username "fiddler" and password "oldsecret123"
    Then I should be signed in as "fiddler"

  Scenario: Alternative flow A3 — Mismatched new password confirmation
    Given I am signed in as "fiddler" with password "oldsecret123"
    When I ask to update my credentials
    And I submit current password "oldsecret123", new password "newsecret456", and confirmation "different789"
    Then I should be informed that the new password and confirmation do not match
    And I should be asked for my current password, new password, and confirmation
    When I submit current password "oldsecret123", new password "newsecret456", and confirmation "newsecret456"
    Then I should be informed that my credentials were updated
