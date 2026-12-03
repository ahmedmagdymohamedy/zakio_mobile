# Branding and Theme — Change Backlog

> Running log of changes to this feature. Every change is one dated line, newest first.
> Format: `- YYYY-MM-DD — <what changed>` (one or two lines max).

## Changes

- 2026-12-03 — `AppIconButton`: the app's icon button (a square secondary key on `ClickableWidget`), first used for the introduction's music key.
- 2026-12-03 — Zakio is on real screens (splash, introduction). New moves: land, think, hop (right / left), point (right / left); celebrate keeps smiling eyes in and out. New: scenes (environments) and `ZakioStage` with four scenes (welcome, puzzle, steps, progress), the ZAKIO wordmark drawn from the logo's letters, theme colour `logo`. The mascot rule now lets agents design new moves and scenes for any flow (owner).
- 2026-12-02 — The app is light by default (brand cream, white cards) and dark when the phone is in dark mode (reverses "dark only", owner). The whole look is decided only in `app_theme.dart` (`AppThemeColors`, `context.appColors`, a guard test); launch screens follow the phone on Android, iOS and web. App icon set from the brand logo (Zakio's head on cream) with `flutter_launcher_icons`.
- 2026-11-28 — Fixed the legs in Sad and Celebrate (owner): sitting knees no longer pop in front and cut the badge — they fade in under it with an edge and soles, apart, hands resting on them; Celebrate's feet dangle below the body instead of kicking up out of sight. New leg channel `spread`.
- 2026-11-28 — Zakio's body now follows the logo's outline exactly (flipper arms, tall round legs with the arch between them, no shadow band); face plate ×1.1 and eyes ×1.26 bigger than the logo for cuteness (owner). Added Celebrate and Sad in the logo look; one-shots pause the walk and face the child.
- 2026-11-28 — Reverted Zakio to the logo look at the owner's request ("too bad, back to the previous version"): the cartoon redraw and its Celebrate and Sad animations are removed; the mascot rule now records that the cartoon look was tried and rejected.
- 2026-11-28 — Zakio redrawn in the cartoon look of `zakio_other_states.png` at the owner's request (reverses the earlier logo-based look): outlines, blue-violet hood, lavender face, white eyes with brows and tears, sky-blue antenna balls, gold-ring badge, mitten hands, legs with round feet; new Celebrate and Sad animations; one-shots now face the child while walking. He is now bluer than the logo and the buttons.
- 2026-11-28 — Deviations from the attachments: purple taken as `#601095` (the PDF's swatch says "4698fc" but its RGB and the SVG say 601095); the logo's slight turn made symmetric (the turn channel reproduces it); antenna balls purple per the logo, not cyan as in `zakio_other_states.png`; a few colours not in the logo (ball sheen, tongue, glow, twinkles, dust, far-limb tone, success green — to confirm).
- 2026-11-28 — Initial user-story documentation authored (business + technical) while implementing the dark-only brand theme (tokens, dark launch screens, 3D press buttons), the design-guidelines and mascot rules, and Zakio drawn in code with idle life, a hello wave and a walk turned 60° away from the camera.
