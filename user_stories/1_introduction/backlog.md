# Introduction and First-Time Onboarding — Change Backlog

> Running log of changes to this feature. Every change is one dated line, newest first.
> Format: `- YYYY-MM-DD — <what changed>` (one or two lines max).

## Changes

- 2026-12-05 — Owner's changes to the pages' animation: Zakio no longer walks between pages (he glides, facing the parent); page 1 only waves (no jump for joy — also on the temporary Coming-soon screen); page 3's climb plays once and he stays on the top step instead of hopping down to climb again.
- 2026-12-04 — The app's Arabic is always Modern Standard Arabic, never a dialect (owner; design guidelines §3b). The introduction's Arabic copy was checked and already is; its wording is still to confirm.
- 2026-12-03 — Intro music changed at the owner's request ("this music is for sleep"): "Happy Vibes" by Ruskerdax (CC0, a light, cheerful loop) replaces "Bluebonnet"; levelled to the same quiet loudness.
- 2026-12-03 — Calm background music in the introduction (owner): "Bluebonnet" by Kistol (CC0, soft piano loop), quiet, fading in and out, paused when the app leaves the screen, iOS silent switch respected, mixed with other audio; a music key (top start corner) mutes it, remembered on the phone. New package `audioplayers`, new `AudioManager`.
- 2026-12-03 — Built the splash (Zakio drops in over the code-drawn ZAKIO wordmark, ≥ 2 s, routing) and the four animated intro pages on one shared Zakio stage, with swipe / Next / Skip / back, dots, haptic and analytics events; authored business + technical. Deviations: the logo is the living mascot + wordmark drawn in code (not the logo image); the splash uses the theme background (cream / night), not a separate "primary brand" colour; sign-in and home are a temporary "Coming soon" screen; events go to the debug log only (no analytics service yet); no music or sounds.
- 2026-12-02 — The splash screen follows the new theme: light (brand cream) by default, dark when the phone is in dark mode (branding_and_theme). No other change.
- 2026-11-28 — The splash screen took the new dark theme (branding_and_theme): dark background instead of white, the purple 3D "Get Started" button. The feature itself is still not built; its story files are authored when it is.
