# UC01 — Register

## Brief description
A new Musician creates a SessionReady account so that they can have their own
Tunebook.

## Actors
- Musician (primary)

## Preconditions
- The Musician does not already have an account.

## Basic flow
1. The Musician asks to create an account.
2. The system asks for a username, credentials (password), and confirmation of
   the credentials.
3. The Musician provides a username, credentials, and confirmation.
4. The system checks that the credentials match the confirmation and that the
   username is not already taken.
5. The system creates the account with an empty Tunebook.
6. The system signs the Musician in.

## Alternative flows
- **A1 — Username already taken** (at step 4): the system informs the Musician
  and asks for a different username; the flow resumes at step 3.
- **A2 — Missing input** (at step 3): if no username or no credentials are
  provided, the system asks again; the flow resumes at step 3.
- **A3 — Credentials mismatch** (at step 4): if the credentials and
  confirmation do not match, the system informs the Musician and asks again;
  the flow resumes at step 3.

## Postconditions
- A new account exists with an empty Tunebook, and the Musician is signed in.
