# UC09 — View Tunebook

## Brief description
The Musician views their whole Tunebook: every Tune with its metadata and practice
history.

## Actors
- Musician (primary)

## Preconditions
- The Musician is signed in (UC02).

## Basic flow
1. The Musician asks to see their Tunebook.
2. The system lists all Tunes in the Tunebook, showing for each: Title, Key
   Signature, Time signature or Type, Length, Dots, Last Practiced
   (empty for Tunes never practiced), and Confidence (if any).

## Alternative flows
- **A1 — Empty Tunebook** (at step 2): the system shows an empty Tunebook and
  invites the Musician to add Tunes (UC03) or import from thesession.org (UC04).

## Postconditions
- The Musician can see the full contents of their Tunebook.
