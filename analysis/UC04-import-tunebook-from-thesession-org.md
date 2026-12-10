# UC04 — Import Tunebook from thesession.org

## Brief description
The Musician bootstraps their SessionReady Tunebook by giving their
thesession.org Member ID or Tunebook URL; SessionReady fetches the Tune list
from thesession.org, resolves each Tune's ABC Notation and metadata from the
local data dump cache first (falling back to the live API on cache miss), and
populates the Musician's Tunebook from it.

## Actors
- Musician (primary)
- thesession.org (secondary)

## Includes
- UC13 (Import Tune from thesession.org) — once per fetched Tune.

## Preconditions
- The Musician is signed in (UC02).
- The Musician has a Member ID or public Tunebook URL on thesession.org.

## Basic flow
1. The Musician asks to import their Tunebook from thesession.org.
2. The system asks for the Musician's thesession.org Member ID or Tunebook URL.
3. The Musician provides the Member ID or Tunebook URL.
4. The system fetches the Musician's Tunebook list from thesession.org and
   confirms how many Tunes were found, offering to proceed or cancel.
5. The Musician confirms on the same page. The system starts importing the Tunes
   in the background and returns immediately to the Tunebook view. For each
   fetched Tune, the background job resolves its first setting from the local
   thesession.org cache first (falling back to the live API on cache miss),
   parses the ABC Notation, and imports it into the Tunebook (included use case
   UC13). If a Tune with the same Title already exists with only a Title (no
   other metadata or Dots), the system enriches it with the imported metadata
   and Dots while preserving its Last Practiced and Confidence; if it already
   has metadata or Dots, it is skipped.
6. The system confirms that the import has started (with the number of Tunes
   being imported).

## Alternative flows
- **A1 — Member not found or fetch fails** (at step 4): the system informs the
  Musician that the Tunebook could not be fetched. The Musician may retry with
  another Member ID or URL (resume at step 3) or add Tunes manually (UC03).
- **A2 — Cancel** (at step 5): the Musician abandons the import; the Tunebook is
  unchanged.

## Postconditions
- The Musician's Tunebook contains the newly imported Tunes (each with no Last
  Practiced and no Confidence), and any previously title-only matching Tunes
  are enriched with metadata and Dots while preserving their practice history.
