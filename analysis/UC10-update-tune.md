# UC10 — Update Tune

## Brief description
The Musician edits an existing Tune in their Tunebook. All points of the Tune may
be changed, including the ABC Notation — if the Tune has ABC Notation, all other
metadata (Key Signature, Time signature or Type, Length, Dots) is re-derived from
it.

## Actors
- Musician (primary)

## Preconditions
- The Musician is signed in (UC02).
- The Tunebook contains the Tune to be updated.

## Basic flow
1. The Musician selects a Tune from the Tunebook (UC09) and asks to update it.
2. The system shows the Tune's current details: Title, Key Signature (tonic
   note and mode), Type and Time signature (beats per bar and beat unit),
   Length (16, 32, 48, 64, or custom), Dots, and ABC Notation if present.
3. The Musician changes any of these details and submits.
4. If the Tune has ABC Notation (either retained or newly provided), the system
   re-derives the Key Signature, Time signature or Type, Length, and Dots
   from the ABC, overriding any manually entered values for those fields.
5. The system validates the entry: the Title is non-empty and does not duplicate
   another Tune's Title in the Tunebook.
6. The system saves the updated Tune. The Tune's Last Practiced and Confidence
   are unchanged.

## Alternative flows
- **A1 — Duplicate Title** (at step 5): if the new Title belongs to a different
  Tune in the Tunebook, the system informs the Musician and asks them to
  disambiguate the Title; the flow resumes at step 3.
- **A2 — System can't parse the ABC** (at step 4): if the ABC is malformed, the system
  informs the Musician and does not save; the flow resumes at step 3.
- **A3 — Removing the ABC** (at step 3): if the Musician clears the ABC Notation,
  the existing metadata fields are kept as-is and become the Tune's
  metadata.
- **A4 — Cancel**: the Musician abandons the update; the Tune is unchanged.

## Postconditions
- The Tune in the Tunebook reflects the Musician's changes, with metadata derived
  from ABC Notation where present. Last Practiced and Confidence are preserved.
