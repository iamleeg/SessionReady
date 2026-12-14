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
   Error (empty for use cases with no Errors). Errors that occurred outside
   every use case (R10) are grouped under "Unattributed".
4. The Administrator chooses a use case (or "Unattributed").
5. The system lists the Error Reports for that use case's Errors in the current
   and previous weeks, newest first, showing for each: when it occurred, the
   use-case step at which it occurred (R9), and a summary of what went wrong.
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
  Nor is a request for a page that does not exist: SessionReady only sends
  Musicians to pages that do.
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
- **R7** — An Error Report never contains a Musician's credentials, nor anything
  a Musician entered into a credentials field, and contains no more about a
  Musician than is needed to diagnose the Error. When an Error happens while the
  system is handling something that includes credentials (as in UC01, UC02 and
  UC14), its report says what kind of failure it was and where in the system it
  happened, but not what the failure said.
- **R8** — Looking at Errors does not change them: counts and Error Reports are
  the same after the Administrator has seen them.
- **R9** — Every Error in a use case is reported with the step at which it
  occurred. The system can identify a step only where an actor interacts with
  it: a Musician's request, the start of background work, or an exchange with
  thesession.org. So an Error during an exchange with thesession.org is
  reported at that exchange's step, and any other Error at the step of the
  Musician's request (or the background work) in progress. That step may belong
  to the including use case: an Error counted against UC13 when included from
  UC03 may be reported at the UC03 step where the Musician submits the Tune.
- **R10** — An Error is Unattributed exactly when it occurs outside every
  use-case step (for example, while serving a page that no use case
  describes). An Unattributed Error has no step.

## Postconditions
- The Administrator knows how many Errors the system has encountered in each
  week and in each use case, and has been able to read the Error Reports for
  the current and previous weeks. No Error count or Error Report has changed.
