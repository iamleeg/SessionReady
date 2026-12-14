# UC18 — View Error Reports

## Brief description
The Administrator sees how often SessionReady has encountered Errors, week by
week and in each use case, and reads detailed Error Reports for the Errors of
the current and previous weeks, so that they can find and diagnose faults that
Musicians run into.

## Actors
- Administrator (primary)

## Preconditions
- The Administrator is signed in (UC02).

## Basic flow
1. The Administrator asks to see Errors.
2. The system shows a histogram of all Errors, with one bar for each week
   (Sunday to Saturday) giving the number of Errors encountered in that week,
   oldest week first and ending with the current week.
3. The system lists every use case the system records Errors for, showing for
   each the number of Errors encountered in it, and the time of its most recent
   Error (empty for use cases with no Errors). Errors the system cannot
   attribute to a use case are grouped under "Unattributed".
4. The Administrator chooses a use case (or "Unattributed").
5. The system lists the Error Reports for that use case's Errors in the current
   and previous weeks, newest first, showing for each: when it occurred, the
   step of the use case at which it occurred (where known), and a summary of
   what went wrong.
6. The Administrator chooses an Error Report.
7. The system shows the full Error Report: when it occurred, the use case and
   step, a description of what went wrong, and the technical detail needed to
   diagnose it (such as where in the system it occurred and the sequence of
   calls that led to it).
8. Optionally, the Administrator returns to the list of Error Reports (resume
   at step 5) or to the histogram and list of use cases (resume at step 2).

## Alternative flows
- **A1 — No Errors** (at step 2): if the system has encountered no Errors, it
  shows a histogram with a single bar of zero for the current week, shows
  every use case with a count of zero, and tells the Administrator that there
  are no Error Reports to see.
- **A2 — No recent Errors in the chosen use case** (at step 5): if the use case
  has no Errors in the current or previous week, the system tells the
  Administrator that there are no Error Reports for that use case; the flow
  resumes at step 2.

## Business rules
- **R1** — An Error is a failure the system did not expect while carrying out a
  use case. An outcome that a use case already handles as one of its
  alternative flows (for example, invalid credentials in UC02) is not an Error.
- **R2** — Each Error is counted against exactly one use case: the one the
  system was carrying out when it occurred. An Error in an included use case
  (for example, UC13 included from UC04) is counted against the included use
  case.
- **R3** — Errors that occur in background work started by a use case (for
  example, the background import in UC04) are counted against that use case.
- **R4** — A week starts at 00:00 UTC on Sunday and ends immediately before
  00:00 UTC on the following Sunday. The current week is the week containing
  the moment the Administrator asks to see Errors, so its bar counts only the
  Errors so far.
- **R5** — The histogram has a bar for every week from the week of the first
  recorded Error to the current week, including weeks with no Errors (shown as
  zero).
- **R6** — The system keeps Error Reports only for Errors in the current and
  previous weeks. The histogram and the counts for each use case include all
  Errors, including those whose Error Reports are no longer kept.
- **R7** — An Error Report never contains a Musician's credentials, and contains
  no more about a Musician than is needed to diagnose the Error.
- **R8** — Looking at Errors does not change them: counts and Error Reports are
  the same after the Administrator has seen them.

## Postconditions
- The Administrator knows how many Errors the system has encountered in each
  week and in each use case, and has been able to read the Error Reports for
  the current and previous weeks. No Error count or Error Report has changed.
