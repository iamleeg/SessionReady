# UC04 — Import Tunebook from thesession.org

## Brief description
The Musician bootstraps their SessionReady Tunebook by giving their thesession.org
username; SessionReady fetches the Tunebook from thesession.org, including ABC
Notation, and populates the Musician's Tunebook from it.

## Actors
- Musician (primary)
- thesession.org (secondary)

## Includes
- UC13 (Import Tune from thesession.org) — once per fetched Tune.

## Preconditions
- The Musician is signed in (UC02).
- The Musician has a username on thesession.org.

## Basic flow
1. The Musician asks to import their Tunebook from thesession.org.
2. The system asks for the Musician's thesession.org username.
3. The Musician provides the username.
4. The system fetches the Musician's Tunebook from thesession.org, including the
   ABC Notation for the Tunes.
5. For each fetched Tune, the system imports it into the Tunebook (included use
   case UC13).
6. The system confirms how many Tunes were imported.

## Alternative flows
- **A1 — Username not found or fetch fails** (at step 4): the system informs the
  Musician that the Tunebook could not be fetched. The Musician may retry with
  another username (resume at step 3) or add Tunes manually (UC03).
- **A2 — Cancel** (at step 5): the Musician abandons the import; the Tunebook is
  unchanged.

## Postconditions
- The Musician's Tunebook contains the Tunes fetched from thesession.org, each
  with no Last Practiced and no Confidence.
