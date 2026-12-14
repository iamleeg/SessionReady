# UC17 — View Musician Count

## Brief description
The Administrator sees how many Musicians are registered with SessionReady, to
understand how widely it is used. The count is a single total: the
Administrator sees no individual Musician's details.

## Actors
- Administrator (primary)

## Preconditions
- The Administrator is signed in (UC02).

## Basic flow
1. The Administrator asks to see the number of registered Musicians.
2. The system counts the Musicians who have an account.
3. The system shows the total.

## Alternative flows
- **A1 — No Musicians** (at step 3): if no Musician has registered, the system
  shows a total of zero.

## Business rules
- **R1** — The count includes every Musician who has registered (UC01) and has
  not deleted their account (UC12), whether or not they are signed in and
  whatever their Tunebook contains.
- **R2** — The count is current at the moment the Administrator asks for it.

## Postconditions
- The Administrator knows how many Musicians are registered. No Musician's
  account, Tunebook, or preferences has changed.
