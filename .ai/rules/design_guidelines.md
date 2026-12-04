---
trigger: always_on
---

# 🚨 MANDATORY: Zakio Design Guidelines 🚨

> Every screen, widget, dialog, sheet and animation follows this, so the whole app looks and
> feels like one product. Code that works but breaks it is **not done**.
>
> Source: the owner (2026-11-28, 2026-12-02) and the brand guideline in
> `user_stories/branding_and_theme/attachments/`. Companion rules: `.ai/rules/zakio_mascot.md`
> (the mascot), `.ai/rules/clean_code.md` (where tokens live).

---

## 1. Two themes, one place

- **Light by default, dark when the phone is in dark mode** (`AppTheme.mode` =
  `ThemeMode.system`; set `ThemeMode.light` there to force light). The light theme stands on
  the brand cream with white cards; the dark one is a smooth, calm night like Duolingo's dark
  theme. Never pure black (`#000000`) as a surface, never pure white for dark-mode body text.
- **The look is decided in ONE place: `lib/app/app_theme.dart`.** It builds both themes from
  the raw values in `AppColors` and carries the colours widgets need in `AppThemeColors`.
  - **Widgets and screens never pick a colour.** They read the theme: `context.appColors` (by
    meaning, below) or `Theme.of(context)` (text styles, the colour scheme).
  - **`AppColors` is read only by `app_theme.dart`** (plus `color_ext.dart`); the mascot's art
    uses `ZakioPalette`, his scenes' props `ZakioScenePalette`. Never `AppColors.x`, `Colors.x` or `Color(0x…)` anywhere else —
    `test/app/theme_guard_test.dart` fails the build if one appears.
  - A new kind of colour is a new field in `AppThemeColors`, with its light and dark values —
    never a colour typed in a widget.
- **Surfaces stack back to front:** `background` → `surface` (cards, sheets, dialogs, inputs)
  → `surfaceRaised` (a card on a card, toasts) → `border` (outlines, dividers, handles).
- **Text:** `textPrimary` for content, `textSecondary` for supporting text, `textMuted` for
  hints and disabled labels.
- **No wrong-colour flash:** the native launch screens follow the phone too — Android
  `app_background` in `values/` (cream) and `values-night/` (night), the iOS
  `LaunchBackground` colour (any / dark), the web page's `prefers-color-scheme`. The system
  bars' icons follow the theme (`AppTheme.systemUiOverlayStyle`).

## 2. Colours — by meaning, from the theme

Every colour a widget uses is an `AppThemeColors` field (`context.appColors.<field>`); the
mascot's own colours are `ZakioPalette`.

| Field | Means | Notes |
|-------|-------|-------|
| `primaryFace` / `primaryLip` / `onPrimary` | The main action of a screen | Purple on the brand purple's lip (`#601095`, the logo's colour), white label — in both themes. |
| `secondaryFace` / `secondaryLip` / `secondaryBorder` / `onSecondary` | The quiet second action | An outlined key on the surface colour. |
| `disabledFace` / `disabledLip` / `onDisabled` | Can't be pressed yet | Flat and quiet. |
| `link` | Text links, soft highlights | The brand purple on light, the brand lavender on dark. |
| `reward` (brand gold) | Stars, rewards, achievements | A fill with a dark label — never text. |
| `success` | Correct, done | Not in the brand guideline — to confirm with the owner. |
| `error` | Wrong answer, errors, destructive actions | A friendly coral (deepened on light so it reads), never alarm red. |
| `info` | Hints and information | The brand blue (deepened on light). |
| `lip`, `scrim`, `mascotShadow`, `mascotGlow` | A clickable's default lip; behind dialogs; Zakio on this background | |

- **Contrast:** body text ≥ 4.5:1 on its surface; large text and icons ≥ 3:1.
- A colour keeps its meaning on every screen: never gold for an error, never coral for a reward.

## 3. Type

- **Cairo** for Arabic and Latin, through `AppFonts`. The brand guideline names *Aktiv
  Grotesk* — a licensed font with no Arabic in its base family — so it is **to confirm with
  the owner**; don't add a font without their yes.
- Weights: 700 for headings and buttons, 600 for titles, 400–500 for body text. Sizes come from
  the theme's `textTheme`.
- **Arabic (RTL) and English on every screen:** directional padding and alignment, mirrored
  arrows, no text clipped in either language.

## 3b. Arabic — always Modern Standard Arabic

> Source: the owner (2026-12-04): the app's Arabic is native Arabic, forever — not the
> Egyptian accent, nor any other.

- **Every Arabic word the user meets is Modern Standard Arabic (fusha)** — never Egyptian,
  Gulf, Levantine, Maghrebi or any other dialect. That holds on every screen, parent zone and
  child zone alike: `assets/translations/ar.json`, Zakio's lines, errors and toasts,
  notifications, the store listing.
- **Spoken Arabic too:** any voice-over, narration or text-to-speech is Modern Standard Arabic
  with a neutral pronunciation — no regional accent.
- **No dialect word or spelling slips in to sound friendly:** the warmth comes from short,
  simple, kind wording.
- **Copy that arrives in a dialect is rewritten in Modern Standard Arabic**, keeping its
  meaning — whether it comes from the owner's chat, a design or a user story. The language an
  agent chats with the owner in never changes this.

## 4. Shape and space

- **Chunky and round:** `AppDimens.radius` for buttons, cards, inputs and tiles;
  `AppDimens.sheetRadius` for dialogs and sheets; outlines are `AppDimens.borderWidth`.
- `AppDimens.screenPadding` from the screen edge; spacing in steps of 4.
- **Tap targets:** at least `AppDimens.parentTouchTarget` on parent screens and
  `AppDimens.childTouchTarget` on child screens.
- A shared design size (radius, outline, press depth, button height, touch target, screen
  padding) is never retyped in a widget — it comes from `AppDimens`.

## 5. Every tap answers — `ClickableWidget`

- **Everything tappable goes through `ClickableWidget`:** buttons, cards, tiles, answer
  choices, icons that do something. It stands on a darker lip, sinks onto it when pressed, and
  gives a light haptic tick — the user always feels the tap.
- **Main actions are `AppButton`:** `AppButtonStyle.primary` for the screen's main action,
  `AppButtonStyle.secondary` for the quiet second one (cancel, back, later); their colours
  come from the theme. A button with no `onTap` turns
  disabled by itself; `isLoading` shows a spinner and ignores taps.
- **Never** for an action: `ElevatedButton`, `FilledButton`, `OutlinedButton`,
  `FloatingActionButton`, `IconButton`, `InkWell`, or a bare `GestureDetector` with no press
  feedback. Ink ripples are off in the theme. `TextButton` only for plain text links (skip,
  terms, not now).
- A new tappable look is a new `AppButtonStyle` (with its colours in `AppThemeColors`) or a
  parameter of `ClickableWidget` — never a second press effect. The lip is a darker shade of
  the face's own colour (or the theme's `lip`).

## 6. Motion

- **Nothing pops:** things enter, leave and change with motion. UI transitions are short
  (about 150–300 ms) — ease-out to enter, ease-in to leave, a springy overshoot for happy
  moments. Durations live in `AppConstants`.
- **Reduced motion is respected** (`MediaQuery.disableAnimations`): decorative motion is cut
  or shortened; the mascot drops to `ZakioLife.lite` by itself.
- Animation never blocks input or delays a decision.

## 6b. Sound

> Source: the owner (2026-12-03): calm background music that never takes attention, starting
> and ending smoothly, paused when the app leaves the screen.

- **Everything goes through `AudioManager`** (`lib/core/managers/audio_manager.dart`) — never
  a player in a screen. A flow asks for its track when it starts (`playMusic`) and lets go
  when it ends (`stopMusic`); the manager does the rest.
- **Music is a bed, not a show:** light, cheerful and steady, no vocals, quiet
  (`AppConstants.musicVolume`) — playful, never pushy. **Not sleepy either:** the owner turned
  down a slow, dreamy solo piano as "music for sleep" (2026-12-03). Level every file to about
  −21 dBFS RMS so tracks sit at the same quiet loudness.
- **Nothing starts or stops abruptly:** music fades in and out (`musicFadeIn`,
  `musicFadeOut`, …); it pauses at once when the app leaves the screen and fades back in on
  return.
- **Polite to the phone:** it mixes with other apps' audio (never stops the parent's
  podcast), follows the iPhone's silent switch, and does not play on the web page.
- **The parent can turn it off** wherever it plays (a music key, `AppIconButton`); the choice
  is remembered on the phone.
- **Files are found, never generated:** CC0 / public domain first, then free libraries that
  allow commercial use in an app with no credit. Small (AAC `.m4a`, about 96 kbps) under
  `assets/audio/`, and every file gets a row in `assets/audio/SOURCES.md` (source, author,
  licence, changes) in the same task.
- **Where sound plays is the owner's call:** today, music in the introduction only. Ask before
  adding music or sound effects to another flow.

## 7. The parent zone and the child zone

Zakio has two audiences. The **child gate** is the moment the app asks the parent to hand the
phone to the child: before it is the **parent zone**, after it the **child zone**. (The gate
itself is not built yet; every child screen follows this from day one.)

- **Parent zone:** clear, calm and trustworthy — readable text, familiar patterns, forms
  allowed.
- **Child zone — the owner's rule: after the child gate, the experience must be very smooth
  and direct for children.**
  1. **Direct:** one thing per screen, one obvious main action — big, centred, impossible to
     miss. Nothing hidden in menus.
  2. **Easy to hit:** large targets with room between them; nothing needs precision,
     long-press, double-tap or a hidden gesture to move on.
  3. **No reading needed to move on:** pictures, icons, the mascot and sound carry the
     meaning; words are few and large.
  4. **Every tap answers at once:** the press and haptic of `ClickableWidget`, plus a sound or
     a mascot reaction where it fits.
  5. **Smooth:** no white flashes, no layout jumps, no bare spinners — while something loads
     the child sees Zakio or a playful animation; data comes from the cache first.
  6. **Kind:** a mistake is met with encouragement, never punishment — no harsh red, no loud
     failure sound, nothing scary. An error offers one big "try again".
  7. **Safe:** no way to settings, parent screens, links, purchases or anything outside the app
     without passing back through the parent; no typing.
  8. **Consistent:** the same controls and gestures everywhere, so a child learns them once.

## 8. The mascot

Zakio is the child's companion and the face of the app: greeting, guiding, celebrating,
encouraging, keeping them company while something loads. He is drawn and animated in code
with `ZakioMascot` — never images — and stands in code-drawn environments through
`ZakioStage` and `ZakioScenes`. **Agents are free to design new moves and scenes and use them
in any flow** (owner, 2026-12-03). **Read `.ai/rules/zakio_mascot.md` before any mascot or
scene work.**

## 9. Accessibility

- `ClickableWidget` is announced as a button; every icon-only control has a semantic label.
- Text scales with the system setting without being clipped.

---

## Self-check before saying "done"

- Does it look right in BOTH the light and the dark theme? Any wrong-colour flash at launch?
- Did every colour come from the theme (`context.appColors` / `Theme.of(context)`)? Any
  `AppColors.`, `Colors.` or `Color(0x…)` outside `app_theme.dart` and the palettes? (The
  guard test says.)
- Is every size and duration a token with the right meaning?
- Does every tappable thing go through `ClickableWidget` / `AppButton`? Any raw Material
  button, `InkWell` or silent `GestureDetector`?
- Does it work in Arabic (RTL) and English? Is every Arabic string (and any Arabic voice) Modern
  Standard Arabic, with no dialect word?
- On a child screen: one clear action, big targets, no reading needed, instant feedback, no
  dead end, nothing harsh, no way out without the parent?
