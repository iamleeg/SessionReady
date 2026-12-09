# UC14 — Update Credentials

## Brief description
The Musician changes the credentials they use to sign in to SessionReady.

## Actors
- Musician (primary)

## Preconditions
- The Musician is signed in (UC02).

## Basic flow
1. The Musician asks to update their credentials.
2. The system asks for their current credentials and the new credentials.
3. The Musician provides both.
4. The system verifies the current credentials.
5. The system replaces the stored credentials with the new credentials.

## Alternative flows
- **A1 — Current credentials invalid** (at step 4): the system informs the
  Musician and asks for the credentials again; the flow resumes at step 3.
- **A2 — Cancel**: the Musician abandons the update; the stored credentials are
  unchanged.

## Postconditions
- The system recognises the new credentials and no longer recognises the old
  credentials.
