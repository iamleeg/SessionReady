# UC15 — Log Out

## Brief description
A signed-in Musician signs out of SessionReady, ending their current Context so
that their Tunebook is no longer accessible until they sign in again.

## Actors
- Musician (primary)

## Preconditions
- The Musician is signed in (UC02).

## Basic flow
1. The Musician asks to sign out.
2. The system ends the Musician's current Context.
3. The system returns to the default view, offering registration (UC01) or login (UC02).

## Alternative flows

None.

## Postconditions
- The Musician's Context no longer exists; the Musician is signed out and their
  Tunebook is no longer accessible without signing in again.
