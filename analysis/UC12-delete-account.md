# UC12 — Delete Account

## Brief description
The Musician deletes their SessionReady account. The system discards their
Tunebook and no longer recognises their credentials.

## Actors
- Musician (primary)

## Preconditions
- The Musician is signed in (UC02).

## Basic flow
1. The Musician asks to delete their account.
2. The system asks for confirmation, warning that the Tunebook will be lost.
3. The Musician confirms.
4. The system deletes the account, the Musician's Tunebook, and their credentials.
5. The system signs the Musician out.

## Alternative flows
- **A1 — Cancel** (at step 3): the Musician does not confirm; the account, the
  Tunebook, and the credentials remain unchanged.

## Postconditions
- The Musician no longer has an account; the system no longer stores their
  Tunebook; the system no longer recognises their credentials.
