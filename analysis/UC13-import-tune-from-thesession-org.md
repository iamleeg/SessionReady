# UC13 — Import Tune from thesession.org

## Brief description
A single Tune is imported from thesession.org into the Musician's Tunebook. The
Tune is identified by its URL on thesession.org — supplied by the Musician when
added individually (UC03), or taken from the fetched thesession.org Tunebook when
importing the whole Tunebook (UC04). The URL is validated to point to
thesession.org before anything is fetched. The Tune's metadata is derived from
its ABC Notation; if the Tune has multiple ABC Notations, the system asks the
Musician to pick one.

## Actors
- Musician (primary)
- thesession.org (secondary)

## Included in
- UC03 (Add Tune to Tunebook) — the Musician gives the URL of a Tune on
  thesession.org instead of entering details or pasting ABC.
- UC04 (Import Tunebook from thesession.org) — for each Tune in the fetched
  Tunebook.

## Preconditions
- The Musician is signed in (UC02).

## Basic flow
1. The Tune is identified by its URL: the Musician supplies the URL (when
   included from UC03), or the system takes the URL from the fetched
   thesession.org Tunebook (when included from UC04).
2. The system validates that the URL points to thesession.org.
3. The system fetches the Tune from thesession.org, including its ABC
   Notation(s).
4. The system derives the Title, Key Signature, Time signature or Type, Length,
   and Dots from the Tune's ABC Notation.
5. The system validates the entry: the Title is non-empty and does not duplicate
   an existing Title in the Tunebook.
6. The system adds the Tune to the Tunebook with no Last Practised and no
   Confidence.

## Alternative flows
- **A1 — URL does not point to thesession.org** (at step 2): the system informs
  the Musician that the URL is not a thesession.org URL and nothing is fetched.
  The Musician may provide another URL (resume at step 1) or abandon the import.
- **A2 — Tune cannot be fetched** (at step 3): the system informs the Musician
  that the Tune could not be fetched. The Musician may provide another URL
  (resume at step 1) or abandon the import.
- **A3 — Multiple ABC Notations** (at step 4): if the Tune has more than one ABC
  Notation, the system presents the settings for the Musician to choose from,
  rendering each setting as engraved Dots by default or as raw ABC Notation
  according to the Musician's Profile preference; the Musician picks one; the
  flow resumes at step 4 with the chosen ABC Notation.
- **A4 — Duplicate Title** (at step 5): if the Title already exists in the
  Tunebook, the system informs the Musician and asks them to disambiguate the
  Title; the flow resumes at step 4 with the disambiguated Title.
- **A5 — ABC cannot be parsed** (at step 4): if the ABC Notation is malformed,
  the system informs the Musician; the flow resumes at step 3, or the Musician
  abandons the import.
- **A6 — Cancel**: the Musician abandons the import at any point; nothing is
  added to the Tunebook.

## Postconditions
- The Tunebook contains the imported Tune, with no Last Practised and no
  Confidence.
