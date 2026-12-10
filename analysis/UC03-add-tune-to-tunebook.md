# UC03 — Add Tune to Tunebook

## Brief description
The Musician adds an individual Tune to their Tunebook, either by entering the
Tune's details manually, by providing its ABC Notation (from which the details
are derived), or by giving the URL of the Tune on thesession.org.

## Actors
- Musician (primary)

## Includes
- UC13 (Import Tune from thesession.org) — if the Musician gives a thesession.org
  URL for the Tune.

## Preconditions
- The Musician is signed in (UC02).

## Basic flow
1. The Musician asks to add a Tune to their Tunebook.
2. The system offers ways to add the Tune: entering the details manually,
   providing ABC Notation, or giving a thesession.org URL.
3. The Musician chooses to enter the details manually and provides the Title
   (required), and optionally the Key Signature (tonic note and mode), Type
   (which prepopulates the Time signature and is remembered), Time signature
   (beats per bar and beat unit), Length (16, 32, 48, 64, or a custom bar
   count), and the Dots.
4. The system validates the entry: the Title is non-empty and does not duplicate
   an existing Title in the Tunebook.
5. The system adds the Tune to the Tunebook with no Last Practised and no
   Confidence.

## Alternative flows
- **A1 — Tune imported from thesession.org** (at step 2): the Musician gives the
  URL of the Tune on thesession.org; the system imports the Tune (included use
  case UC13).
- **A2 — Tune added from ABC Notation** (at step 2): the Musician provides ABC
  Notation instead. The system derives the Title, Key Signature, Time signature or
  Type, Length, and Dots from the ABC, then continues at step 4.
- **A3 — Duplicate Title** (at step 4): if the Title already exists in the
  Tunebook, the system informs the Musician and asks them to disambiguate the
  Title; the flow resumes at step 3.
- **A4 — ABC cannot be parsed** (branch A2): if the ABC is missing required
  information or is malformed, the system informs the Musician and offers manual
  entry; the flow resumes at step 3.
- **A5 — Cancel**: the Musician abandons the add at any point; nothing is added.

## Postconditions
- The Tunebook contains the new Tune, with no Last Practised and no Confidence.
