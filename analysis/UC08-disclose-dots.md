# UC08 — Disclose Dots

*This use case extends UC05 (View Suggested Tune).*

## Brief description
When the suggested Tune has ABC Notation in the Tunebook, the Musician can
optionally cycle through revealing the Dots: first the first four bars, then
the whole score, then hiding the Dots again (using the `d` shortcut or on-screen
controls). Dots are rendered as sheet music by default, or as raw ABC Notation
according to the Musician's Profile preference. Each reveal is a one-off for
that Suggestion; nothing is remembered between Suggestions.

## Actors
- Musician (primary)

## Preconditions
- A Tune is currently suggested (UC05).
- The suggested Tune has ABC Notation in the Tunebook.

## Basic flow
1. From the Suggestion view, the Musician asks to see the Dots.
2. The system displays the first four bars of the Tune.
3. The Musician asks to see the rest.
4. The system displays the whole score.
5. Optionally, the Musician asks to hide the Dots again, returning to no music displayed for the current Suggestion.

## Alternative flows
- **A1 — Stop after four bars** (at step 3): the Musician does not ask for more;
  the use case ends after step 2.

## Postconditions
- The Musician sees the first four bars and optionally the whole score of the suggested Tune.
