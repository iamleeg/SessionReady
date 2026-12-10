# UC11 — Remove Tune

## Brief description
The Musician removes a Tune from their own Tunebook.

## Actors
- Musician (primary)

## Preconditions
- The Musician is signed in (UC02).
- The Tunebook contains the Tune to be removed.

## Basic flow
1. The Musician selects a Tune from the Tunebook (UC09) and asks to remove it.
2. The system asks for confirmation.
3. The Musician confirms.
4. The system removes the Tune, with its Last Practised and Confidence, from the
   Tunebook.

## Alternative flows
- **A1 — Cancel** (at step 3): the Musician does not confirm; the Tune remains in
  the Tunebook.

## Postconditions
- The Tune no longer exists in the Musician's Tunebook.
