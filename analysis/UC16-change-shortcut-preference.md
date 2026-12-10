# UC16 — Change Shortcut Preference

## Brief description
The Musician chooses whether SessionReady responds to Shortcuts: single keys
that act on a Suggestion. Musicians who use speech input, or who are prone to
pressing keys by accident, can trigger Shortcuts without meaning to, so they
need to be able to disable them (WCAG 2.1 success criterion 2.1.4, Character
Key Shortcuts). Shortcuts are enabled until the Musician disables them.

## Actors
- Musician (primary)

## Preconditions
- The Musician is signed in (UC02).

## Basic flow
1. The Musician asks to see their Profile.
2. The system displays the preferences, showing that Shortcuts are currently
   enabled.
3. The Musician asks to disable Shortcuts.
4. The system stores the preference and confirms the change.
5. From now on, when the system suggests a Tune (UC05), it does not respond to
   Shortcuts or show hints for them.

## Alternative flows
- **A1 — Enable Shortcuts** (at step 2): if Shortcuts are already disabled, the
  system shows that they are disabled. The Musician asks to enable Shortcuts;
  the system stores the preference and confirms the change. From now on, when
  the system suggests a Tune, it responds to Shortcuts and shows hints for them.
- **A2 — Cancel** (at step 3): the Musician leaves their Profile without
  changing the preference; the preference is unchanged.

## Business rules
- **R1** — Shortcuts are enabled for a newly registered Musician (UC01).
- **R2** — The preference belongs to the Musician, so it lasts from one SignIn
  to the next and does not affect any other Musician.
- **R3** — The preference applies to every Shortcut: either all are enabled, or
  all are disabled.
- **R4** — Whatever the preference, the Musician can do everything a Shortcut
  does by using the on-screen controls, including from the keyboard.
- **R5** — Changing this preference leaves the Musician's other preferences
  unchanged, and changing those leaves this one unchanged.

## Postconditions
- The system responds to Shortcuts only if the Musician's preference is that
  they are enabled.
