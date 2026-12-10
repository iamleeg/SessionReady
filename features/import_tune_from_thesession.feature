Feature: UC13 — Import Tune from thesession.org
  As a signed-in Musician
  I want to import a Tune into my Tunebook from a thesession.org URL
  So that I don't have to transcribe it manually

  Scenario: Basic flow — Single-setting Tune imported from local cache
    Given the local thesession.org cache contains tune 10935 "The Banshee" (reel) with 1 setting in "Gmaj"
    And I am signed in as "fiddler" with password "secret123"
    When I ask to add a Tune to my Tunebook
    And I submit thesession.org URL "https://thesession.org/tunes/10935"
    Then my Tunebook should include "The Banshee"
    And "The Banshee" should have key "G" "major", type "reel", time signature 4/4, length 32, and no Last Practised or Confidence

  Scenario: Alternative flow A1 — URL does not point to thesession.org
    Given I am signed in as "fiddler" with password "secret123"
    When I ask to add a Tune to my Tunebook
    And I submit thesession.org URL "https://example.com/tunes/10935"
    Then I should be informed that the URL is not a thesession.org URL
    And I should have an empty Tunebook when I visit it

  Scenario: Alternative flow A2 — Tune cannot be fetched
    Given I am signed in as "fiddler" with password "secret123"
    And thesession.org cannot be reached for tune 999999
    When I ask to add a Tune to my Tunebook
    And I submit thesession.org URL "https://thesession.org/tunes/999999"
    Then I should be informed that the Tune could not be fetched
    And I should have an empty Tunebook when I visit it

  Scenario: Alternative flow A3 — Multiple ABC settings on thesession.org
    Given the local thesession.org cache contains tune 1 "Cooley's" (reel) with settings in "Edor" and "Gmaj"
    And I am signed in as "fiddler" with password "secret123"
    When I ask to add a Tune to my Tunebook
    And I submit thesession.org URL "https://thesession.org/tunes/1"
    Then I should be asked to choose an ABC setting for "Cooley's"
    When I choose the "Gmaj" setting
    Then my Tunebook should include "Cooley's"
    And "Cooley's" should have key "G" "major", type "reel", time signature 4/4, length 32, and no Last Practised or Confidence

  Scenario: Alternative flow A4 — Duplicate Title on import
    Given the local thesession.org cache contains tune 10935 "The Banshee" (reel) with 1 setting in "Gmaj"
    And I am signed in as "fiddler" with password "secret123"
    And my Tunebook already contains a Tune titled "The Banshee"
    When I ask to add a Tune to my Tunebook
    And I submit thesession.org URL "https://thesession.org/tunes/10935"
    Then I should be informed that a Tune with that Title already exists
    And I should be asked to enter Tune details
    When I enter a Tune with Title "The Banshee (thesession)"
    Then my Tunebook should include "The Banshee"
    And my Tunebook should include "The Banshee (thesession)"

  Scenario: Alternative flow A6 — Cancel while choosing an ABC setting
    Given the local thesession.org cache contains tune 1 "Cooley's" (reel) with settings in "Edor" and "Gmaj"
    And I am signed in as "fiddler" with password "secret123"
    When I ask to add a Tune to my Tunebook
    And I submit thesession.org URL "https://thesession.org/tunes/1"
    Then I should be asked to choose an ABC setting for "Cooley's"
    When I cancel adding the Tune
    Then I should have an empty Tunebook
