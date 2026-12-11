# UC14 — Update Credentials

## Brief description
The Musician changes the credentials they use to sign in to SessionReady.

## Actors
- Musician (primary)

## Preconditions
- The Musician is signed in (UC02).

## Basic flow
1. The Musician asks to update their credentials.
2. The system asks for their current credentials, the new credentials
   (password), and confirmation of the new credentials.
3. The Musician provides all three.
4. The system verifies the current credentials and checks that the new
   credentials are provided and match the confirmation.
5. The system replaces the stored credentials with the new credentials.
6. The system ends any other SignIns the Musician has, keeping their current
   SignIn.

## Alternative flows
- **A1 — Current credentials invalid** (at step 4): the system informs the
  Musician and asks for the credentials again; the flow resumes at step 3.
- **A2 — Cancel**: the Musician abandons the update; the stored credentials are
  unchanged.
- **A3 — Missing or mismatched new credentials** (at step 4): if the new
  credentials are missing or do not match the confirmation, the system informs
  the Musician and asks again; the flow resumes at step 3.

## Postconditions
- The system recognises the new credentials and no longer recognises the old
  credentials.
- The Musician's current SignIn is the only SignIn they have.
