# UC05 — View Suggested Tune

## Brief description
SessionReady shows the Musician a Suggestion, chosen at random from their
Tunebook and weighted towards Tunes they have not practiced recently and Tunes
that have low Confidence. The Suggestion shows the Title, Key Signature, and
Time signature (or Type) if known, along with Last Practiced and Confidence if
previously recorded, because Musicians typically play in Sessions without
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
   has already suggested in the current SignIn, unless the Tunebook contains no
   more unsuggested Tunes — in which case it resets the candidate pool while
   still avoiding the immediately previously-suggested Tune unless the Tunebook
   contains only one Tune.
3. The system displays the Tune's Title, its Key Signature and Time signature
   or Type if they are known, and its Last Practiced date (and Confidence, if
   recorded) if the Tune has previously been practiced.

## Alternative flows
- **A1 — Empty Tunebook**: if the Tunebook is empty, the system invites the
  Musician to add Tunes (UC03) or import from thesession.org (UC04) instead of
  suggesting a Tune.

## Extension points
- **Disclose Dots** (UC08): from this view, if the suggested Tune has ABC
  Notation in the Tunebook, the Musician may optionally reveal part or all of
  the Dots.

## Postconditions
- A Suggestion is displayed with Title, known metadata (Key Signature, Time
  signature/Type), and prior practice history (Last Practiced and Confidence,
  if recorded), without showing the Dots unless the Musician invokes UC08.
- The Musician may then record practice (UC06) or skip the Tune (UC07).
