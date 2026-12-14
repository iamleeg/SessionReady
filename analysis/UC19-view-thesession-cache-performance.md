# UC19 — View thesession.org Cache Performance

## Brief description
The Administrator sees how often the system finds a Tune it needs in the local
cache of thesession.org data (a Cache Hit), and how often it has to fall back to
fetching the Tune from thesession.org itself (a Cache Miss), so that they can
judge whether the cache is up to date and whether SessionReady is placing
avoidable load on thesession.org.

## Actors
- Administrator (primary)

## Preconditions
- The Administrator is signed in (UC02).

## Basic flow
1. The Administrator asks to see thesession.org cache performance.
2. The system shows a histogram of lookups, with one bar for each week (Sunday
   to Saturday), oldest week first and ending with the current week. Each bar
   shows the number of Cache Hits and Cache Misses in that week, and the
   proportion of that week's lookups that were Cache Hits, as a whole
   percentage.
3. The system shows the totals of Cache Hits and Cache Misses over the same
   weeks, and the overall proportion of lookups that were Cache Hits.

## Alternative flows
- **A1 — No lookups** (at step 2): if the system has never looked up a Tune
  from thesession.org, it shows a histogram with a single empty bar for the
  current week, tells the Administrator that there are no lookups to report,
  and shows no proportion. The use case ends: there are no totals to show.
- **A2 — No lookups in a week** (at step 2): a week in which the system looked
  up no Tune shows zero Cache Hits and zero Cache Misses, and no proportion.

## Business rules
- **R1** — A lookup happens each time the system needs a Tune from
  thesession.org: when importing a Tune (UC13), whether included from adding a
  Tune (UC03) or importing a Tunebook (UC04).
- **R2** — A lookup is a Cache Hit if the system finds the Tune in the local
  cache, and a Cache Miss if it has to fetch the Tune from thesession.org. A
  Cache Miss is counted whether or not the fetch from thesession.org succeeds.
- **R3** — Fetching a Musician's Tunebook list from thesession.org (UC04,
  step 4) is not a lookup: the system never serves it from the cache.
- **R4** — Refreshing the cache from thesession.org's data is not a lookup, and
  is not counted as a Cache Hit or a Cache Miss.
- **R5** — A week starts at 00:00 UTC on Sunday and ends immediately before
  00:00 UTC on the following Sunday. The current week is the week containing
  the moment the Administrator asks to see cache performance, so its bar counts
  only the lookups so far.
- **R6** — The histogram has a bar for every week from the week of the first
  recorded lookup to the current week, including weeks with no lookups.
- **R7** — Looking at cache performance does not itself change the counts.
- **R8** — If the system cannot count a lookup, the lookup itself still
  succeeds or fails as it would have; that lookup goes uncounted, and it is not
  an Error (UC18).

## Postconditions
- The Administrator knows, for each week, how often lookups of thesession.org
  Tunes were Cache Hits and how often they were Cache Misses. The counts and the cache
  are unchanged.
