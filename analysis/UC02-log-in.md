# UC02 — Log In

## Brief description
An existing Musician signs in to SessionReady to access their own Tunebook.

## Actors
- Musician (primary)

## Includes
- UC05 (View Suggested Tune) — after sign-in, if the Tunebook contains Tunes.

## Preconditions
- The Musician has an account.
- The Musician's Tunebook contains Tunes.

## Basic flow
1. The Musician asks to sign in.
2. The system asks for their username and credentials.
3. The Musician provides their username and credentials.
4. The system verifies the credentials.
5. The system signs the Musician in and shows a Suggestion (included use case UC05).

## Alternative flows
- **A1 — Invalid credentials** (at step 4): the system informs the Musician that
  sign-in failed and asks for the credentials again; the flow resumes at step 3.
- **A2 — Empty Tunebook** (at step 5): if the Tunebook is empty, the system shows
  the Tunebook instead (included use case UC09).
- **A3 — Too many sign-in attempts** (at step 4): if there have been too many
  sign-in attempts from the same source recently (R1), the system does not
  check the credentials. It tells the Musician that sign-in is temporarily
  unavailable and that they can try again later; the Musician is not signed
  in.

## Business rules
- **R1** — The system accepts at most 10 sign-in attempts from the same source
  in any 3 minutes, whether they succeed or fail, and refuses any further
  attempts from that source until the 3 minutes have passed.
- **R2** — A Musician who is an Administrator signs in in the same way as any
  other Musician.

## Postconditions
- The Musician is signed in; their Tunebook is available.
