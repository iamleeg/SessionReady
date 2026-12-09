# UC07 — Skip Suggested Tune

## Brief description
The Musician asks SessionReady to suggest a different Tune without recording any
practice for the current one.

## Actors
- Musician (primary)

## Includes
- UC05 (View Suggested Tune) — after skipping, the system suggests another Tune.

## Preconditions
- A Tune is currently suggested (UC05).
- The Tunebook contains at least one unsuggested Tune.

## Basic flow
1. The Musician asks to skip the suggested Tune.
2. The system selects another Tune from the Tunebook, excluding the skipped Tune. (included UC05)

## Alternative flows
None.

## Postconditions
- The system makes another Suggestion.
