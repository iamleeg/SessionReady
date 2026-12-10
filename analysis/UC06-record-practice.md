# UC06 — Record Practice

## Brief description
After practising the suggested Tune, the Musician tells SessionReady they are
done. SessionReady updates the Tune's Last Practised, then suggests another Tune.

## Actors
- Musician (primary)

## Includes
- UC05 (View Suggested Tune) — after recording, the system suggests the next Tune.

## Preconditions
- A Tune is currently suggested (UC05).

## Basic flow
1. The Musician indicates they have finished practising the suggested Tune without supplying a Confidence.
2. The system records the current time as the Tune's Last Practised. The Tune's
   Confidence is unchanged.
3. The system selects and displays the next suggested Tune (included use case
   UC05).

## Alternative flows
- **A1 — Confidence supplied** (at step 1): the Musician indicates they have
  finished practising the suggested Tune and provides a Confidence from 1 to 3
  (each presented with descriptive supporting text); the system records the
  current time as the Tune's Last Practised and stores the Confidence as the
  Tune's Confidence (replacing any previous Confidence); the flow resumes at
  step 3.
- **A2 — No unsuggested Tunes remain** (at step 3): if every Tune in the
  Tunebook has already been suggested in the current SignIn, the system suggests
  a previously suggested Tune, always avoiding the immediately
  previously-suggested Tune unless the Tunebook contains only one Tune.

## Postconditions
- The practised Tune's Last Practised is updated, and its Confidence is updated if one was given.
- A new Suggestion is made.
