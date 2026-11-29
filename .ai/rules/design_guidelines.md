---
trigger: always_on
---

# 🚨 MANDATORY: Zakio Design Guidelines 🚨

> Every screen, widget, dialog, sheet and animation follows this, so the whole app looks and
> feels like one product. Code that works but breaks it is **not done**.
>
> Source: the owner (2026-11-28) and the brand guideline in
> `user_stories/branding_and_theme/attachments/`. Companion rules: `.ai/rules/zakio_mascot.md`
> (the mascot), `.ai/rules/clean_code.md` (where tokens live).

---

## 1. One theme: a smooth dark theme

- **Zakio is dark-only.** There is no light theme and no theme switch: no `darkTheme` /
  `ThemeMode`, no white or light screen backgrounds, no white sheets, dialogs or cards.
- **Smooth dark, like Duolingo's dark theme:** deep, calm and soft. Never pure black
  (`#000000`) as a surface, never pure white for body text.
- **Surfaces stack back to front:** `background` → `surface` (cards, sheets, dialogs, inputs)
  → `surfaceRaised` (a card on a card, toasts) → `border` (outlines, dividers, handles).
- **Text:** `textPrimary` for content, `textSecondary` for supporting text, `textMuted` for
  hints and disabled labels.
- **No white flash anywhere:** the native launch screens (Android `app_background`, iOS
  `LaunchScreen.storyboard`, web `manifest.json`) use the same background, and the system
  bars use light icons on every screen (`appSystemUiOverlayStyle`).

## 2. Colours — tokens only, each with one meaning

Every colour comes from `AppColors` (the UI) or `ZakioPalette` (the mascot). Never
`Colors.x` or `Color(0x…)` in a widget.

| Token | Means | Notes |
|-------|-------|-------|
| `brandPurple` `#601095` | The brand | The logo, the mascot, the 3D lip under primary buttons. Too dark for text or a button face on the dark background. |
| `primary` | The main action of a screen | Buttons, focus, selection, progress. The brand purple lifted to read on dark. |
| `brandLavender` | Secondary accent | Text links, soft highlights. |
| `reward` (brand gold) | Stars, rewards, achievements | A dark label on it, never white. |
| `success` | Correct, done | Not in the brand guideline — to confirm with the owner. |
| `error` (brand coral) | Wrong answer, errors, destructive actions | A friendly coral, never alarm red. |
| `info` (brand blue) | Hints and information | |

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
- **Main actions are `AppButton`:** `AppButtonColors.primary` for the screen's main action,
  `secondary` for the quiet second one (cancel, back, later). A button with no `onTap` turns
  disabled by itself; `isLoading` shows a spinner and ignores taps.
- **Never** for an action: `ElevatedButton`, `FilledButton`, `OutlinedButton`,
  `FloatingActionButton`, `IconButton`, `InkWell`, or a bare `GestureDetector` with no press
  feedback. Ink ripples are off in the theme. `TextButton` only for plain text links (skip,
  terms, not now).
- A new tappable look is a new preset in `AppButtonColors` or a parameter of
  `ClickableWidget` — never a second press effect. The lip is a darker shade of the face's own
  colour (or `AppColors.lip`).

## 6. Motion

- **Nothing pops:** things enter, leave and change with motion. UI transitions are short
  (about 150–300 ms) — ease-out to enter, ease-in to leave, a springy overshoot for happy
  moments. Durations live in `AppConstants`.
- **Reduced motion is respected** (`MediaQuery.disableAnimations`): decorative motion is cut
  or shortened; the mascot drops to `ZakioLife.lite` by itself.
- Animation never blocks input or delays a decision.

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
with `ZakioMascot` — never images. **Read `.ai/rules/zakio_mascot.md` before any mascot work.**

## 9. Accessibility

- `ClickableWidget` is announced as a button; every icon-only control has a semantic label.
- Text scales with the system setting without being clipped.

---

## Self-check before saying "done"

- Is every background, sheet and dialog dark? Any white or light surface, or a white flash?
- Is every colour, size and duration a token with the right meaning?
- Does every tappable thing go through `ClickableWidget` / `AppButton`? Any raw Material
  button, `InkWell` or silent `GestureDetector`?
- Does it work in Arabic (RTL) and English?
- On a child screen: one clear action, big targets, no reading needed, instant feedback, no
  dead end, nothing harsh, no way out without the parent?
