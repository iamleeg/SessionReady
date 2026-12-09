# UC05 — View Suggested Tune

## Brief description
SessionReady shows the Musician a Suggestion, chosen at random from their
Tunebook and weighted towards Tunes they have not practiced recently and Tunes
that have low Confidence. The Suggestion shows only the Title, Key Signature, and
Time signature (or Type), because Musicians typically play in Sessions without
the music; the Dots are shown only if the Musician asks for them.

## Actors
- Musician (primary)

## Preconditions
- The Musician is signed in (UC02).
- The Musician's Tunebook contains at least one Tune.

## Basic flow
1. The Musician opens the default view (or the system shows it automatically).
2. The system selects a Tune at random from the Tunebook, weighted towards Tunes
   with an older Last Practiced and lower Confidence. The system avoids Tunes it
   has already suggested in the current session, unless the Tunebook contains no
   more unsuggested Tunes.
3. The system displays the Tune's Title, and its Key Signature and Time signature
   or Type if they are known.

## Alternative flows
- **A1 — Empty Tunebook**: if the Tunebook is empty, the system invites the
  Musician to add Tunes (UC03) or import from thesession.org (UC04) instead of
  suggesting a Tune.

## Extension points
- **Disclose Dots** (UC08): from this view, if the suggested Tune has ABC
  Notation in the Tunebook, the Musician may optionally reveal part or all of
  the Dots.

## Postconditions
- A Suggestion is displayed with Title, Key Signature, and Time signature/Type
  only, unless the Musician invokes UC08 to see the Dots.
- The Musician may then record practice (UC06) or skip the Tune (UC07).
