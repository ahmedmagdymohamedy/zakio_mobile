# Branding and Theme — Technical
_The light and dark themes decided in one place, the design tokens, the app icon, the shared press feedback and button, the design and mascot rules, and Zakio — the mascot drawn and animated in code._

## How it works
**Theme — one place.** `lib/app/app_theme.dart` decides the whole look. `AppTheme.light(context)` / `AppTheme.dark(context)` build the two `ThemeData`s from one builder: a `ColorScheme` and the `AppThemeColors` theme extension (`light` / `dark` const sets), Cairo through `AppFonts`, ink ripples off (`NoSplash`), inputs, dialogs, sheets, text links. `AppTheme.mode` is `ThemeMode.system` (light by default, dark when the phone is; `ThemeMode.light` there forces light). `MyApp` passes `theme`, `darkTheme` and `themeMode`, and its builder wraps every route in an `AnnotatedRegion` with `AppTheme.systemUiOverlayStyle(brightness)`, so the system-bar icons read on either background. `AppThemeColors` carries every colour a widget may use, by meaning — surfaces, text tones, primary / secondary / disabled button faces, lips and labels, the default lip, link, success, error, reward, info, scrim, and Zakio's floor shadow and back-glow — and lerps them when the mode changes. Widgets read it with `context.appColors` (`lib/core/extensions/build_context_ext.dart`; it falls back to the light / dark set by brightness when no extension is present, e.g. a bare test app). `test/app/theme_guard_test.dart` fails if `AppColors.`, `Colors.` or `Color(0x` appears in `lib/` outside `app_theme.dart`, `app_colors.dart`, `color_ext.dart` and `zakio_palette.dart`.

**Launch screens follow the phone.** Android: `@color/app_background` is the cream in `values/colors.xml` and the night colour in `values-night/colors.xml`; the light launch theme is `Theme.Light.NoTitleBar`, the night one `Theme.Black.NoTitleBar`. iOS: `LaunchScreen.storyboard` uses the `LaunchBackground` named colour (`Assets.xcassets/LaunchBackground.colorset`, any = cream, dark = night). Web: `index.html` sets the body background with `prefers-color-scheme`; `manifest.json` uses the cream.

**App icon.** `flutter_launcher_icons` (dev dependency, config `flutter_launcher_icons.yaml`, run `dart run flutter_launcher_icons`) generates every Android, iOS and web icon from `assets/app_icon/app_icon.png` (Zakio's head cut from the brand's `full color logo@4x.png`, 78 % of the height, on the brand cream `#FFF9EF`) and, for Android adaptive icons, `assets/app_icon/app_icon_foreground.png` (the head alone, sized so that after the launcher's 16 % inset every pixel sits inside a circle of 31 % of the icon — round masks never clip the antenna balls) on the cream `ic_launcher_background`. iOS icons have no alpha (`remove_alpha_ios`). These two images are not bundled into the app.

**Tokens.** `AppColors` (`lib/core/resources/app_colors.dart`) holds only raw values — the brand palette (purple `#601095`, lavender, cream, coral, gold, blue), the shared action colours (`primary` `#9038D9` with white text) and the light / dark sets (light: cream background, white surfaces, deep-purple text `#2B1740` 15:1 on cream, secondary `#6B6080` 5.5:1, muted `#8E879C` 3.3:1, success / error / info deepened to ≥ 4.5:1 as text on cream; dark: as before). Only `app_theme.dart` (and `color_ext.dart`) read it. `AppDimens` holds the shared design sizes; `AppConstants.pressDuration` the press timing.

**Press feedback.** `ClickableWidget` (the owner's widget, kept) draws a lip under its child and lifts the child `AppDimens.pressDepth` above it; tap-down sinks it with a light haptic, tap-up / cancel raises it with another. It takes a lip colour and radius, defaults to the theme's `lip`, and is announced as a button. `AppButton` is built on it with an `AppButtonStyle` — `primary` or `secondary` (an outlined key), disabled automatically when `onTap` is null — whose colours come from `context.appColors`; `isLoading` shows a spinner and ignores taps.

**Rules.** `.ai/rules/design_guidelines.md` (two themes decided in one place, colours by meaning, type, shape, every tap through `ClickableWidget`, motion, the parent zone vs the child zone after the child gate, the mascot, accessibility) and `.ai/rules/zakio_mascot.md` (how Zakio is drawn and animated, and the recipe for a new animation). Thin pointers in `.claude/rules`, `.cursor/rules`, `.agent/rules`, `.agents/rules`. `.ai/rules/clean_code.md`'s table now points to `AppDimens`, `ClickableWidget` / `AppButton` and the mascot folder.

**Zakio, the mascot** (`lib/presentation/widgets/zakio_mascot/`) ports the Megz figure engine from sweetgathering — a pose of numeric channels solved every frame by a controller, springs for follow-through, animations ("moves") as pure functions of time, effects as stateless clock-driven particles — and extends it:
- **Turning (2.5D):** a `turn` channel. Head and torso are lathes (`ZakioLathe`, a radius per height sampled once from their outline), so their silhouettes stay while the face plate, eyes, cheeks, mouth and badge are projected round the surface and foreshortened; the far eye hides. The face is recessed (`ZakioRig.faceLimit`, 72°) so the hood's rim frames it from the side; the badge stops at 78°. Arms and legs are placed in a 3D body frame (`raise` out to the side, `swing` toward the facing direction) and seen through the turn; limbs round the far side are drawn behind the torso in a darker tone; near arms in front with the logo's crease (from below the shoulder) and, only as he turns, a thin edge. Legs stay behind the torso unless they point at the camera by more than 22 units (`ZakioLimb.forward`, sitting) — then they are drawn over the torso but under the badge (so the badge is never cut), with a soft hoodShade edge and a darker sole that fade in over the next 7 units (no visible switch). An arm reaching toward the camera (`forward` > 10) gets the same edge, so a hand on a knee doesn't melt into it. Legs can also open sideways (`ZakioLegPose.spread`). Facing the camera each foot is exactly its leg's round end (the logo's legs); turned, it flattens and grows a toe. `headTurn` lets the head lead a turn.
- **Shape:** the body follows the logo's outline (parsed from the SVG body path and made symmetric): the trunk widest at the hands and narrowing into two tall round legs with an arch between them, flipper arms rooted under the head. The face plate is the logo's ×1.1 wide and ×1.06 tall, the eyes ×1.26 with bigger shines, the mouth and cheeks moved down to fit — the owner's "bigger face and eyes, more cuteness" (2026-11-28). No shadow band under the head or across the legs, as in the logo.
- **Face channels:** gaze, eye scale, lids (`lidTop`, `lidTilt` for worried / cross), blink and wink, happy squint, brows (`brow`, `browTilt`, `browRaise`), smile / frown, open mouth with tongue, cheeks, `teary` (blue welling at the bottom of the eyes) and `tear` (copied, never blended, so it never rolls back up).
- **Layered moves:** one loop slot (walk) and one one-shot slot (wave) run together; channels add up, the one-shot's face wins. Loops get a 0 → 1 weight ramp from the controller on start and back to 0 on stop. Interrupted moves blend out (0.22 s carry).
- **Move-owned effects:** each move can paint behind / in front of the figure from `ZakioFxFrame`'s world points (hands, shoulders, feet, head top), and keep drawing for an `fxTail` after it ends.
- **Antenna springs:** each antenna is a damped spring driven by the head's travel, the turn speed and `antennaPerk`, so every move gets bounce and lag for free.

The animations: **`ZakioWave`** (2.4 s one-shot: dip, pop up, elbow-out wave beside the head at 2.8 Hz, head tilt, open smile; motion arcs trailing the hand and four gold/lavender twinkles), **`ZakioCelebrate`** (2.6 s one-shot: crouch, 44-unit jump with both arms in a wide V and the feet dangling and fluttering (lift kept ≤ 5 so the round feet always show below the body), laughing ^ ^ eyes and open mouth, landing squash, a second 18-unit hop; 20 confetti strips in the brand's colours launched above the jump with drag, gravity, flutter and spin over 1.9 s, six white/gold twinkles), **`ZakioSad`** (4.4 s one-shot: sigh, sits on the floor — body lowered 20, legs swung 1.1 rad toward the camera and spread 0.9 rad so the knees show either side of the badge, hands resting on the knees — antennae droop, worried lids and brows, frown, eyes well up, a tear rolls, sniffles; a flat grey cloud drifts in with a six-drop drizzle; stands back up to rest). Every one-shot calls `ZakioMoveKit.faceTheChild` (takes back 92 % of a walking turn) and uses `ZakioMoveKit.facingSide` for its arm, because a hand raised from the side would hide behind the big head; celebrate and sad also call `ZakioMoveKit.pauseLoop`, which holds the walk's steps, arm swing and bob still under them, so he stops, does it, and walks on. Then **`ZakioWalk`** (loop: turns 60° toward the walking side, 0.84 s two-step cycle with leg swing 0.6 rad and 11-unit foot lift, body bob 5.5 units, squash after each footfall, forward lean and waddle, counter-swinging arms, late head bob, dust puffs behind each heel; `travelSpeed` is the planted foot's average backward speed — moving the widget at it keeps the foot nearly still; the stance is sinusoidal, so a little slide remains).

## Key components
- `lib/app/app_theme.dart` — `AppTheme` (`light`, `dark`, `mode`, `systemUiOverlayStyle`) and `AppThemeColors` (the colours by meaning, light and dark).
- `lib/app/app.dart` — `MyApp`: both themes, the mode and the system-bar region.
- `lib/core/extensions/build_context_ext.dart` — `context.appColors`.
- `lib/core/resources/app_colors.dart` (raw values, read only by the theme), `app_dimens.dart`, `app_constants.dart`.
- `lib/core/extensions/color_ext.dart` — readable foreground on a colour (the light theme's ink on light colours, the dark theme's on dark).
- `lib/core/managers/dialogs_managers.dart` — dialogs, sheets and toasts in the theme's colours.
- `lib/presentation/widgets/clickable_widget.dart`, `app_button.dart` (`AppButton`, `AppButtonStyle`).
- `test/app/theme_guard_test.dart` — no colour outside the theme and the palettes.
- `flutter_launcher_icons.yaml`, `assets/app_icon/` — the app icon's source and generation.
- `lib/presentation/widgets/zakio_mascot/zakio_mascot.dart` — `ZakioMascot` widget (one ticker, `RepaintBoundary`, sleeps in `lite`), exports the controller, moves and registry.
- `…/engine/` — `ZakioPose` (channels), `ZakioController` (layers and springs, `play` / `loop` / `stop`, `ZakioLife`), `ZakioMove` / `ZakioMoveFrame` / `ZakioMoveRun`, `ZakioCurves` / `ZakioSpring`.
- `…/drawing/` — `ZakioMetrics` (240 × 300 design canvas, ground at 292), `ZakioPalette` (colours by SVG class), `ZakioRig` (every measurement from the SVG, built once), `ZakioLathe` + `ZakioView`, `ZakioLimb`, `ZakioBodyPainter`, `ZakioHeadPainter` (antennae, hood, face plate), `ZakioEyePainter`, `ZakioFacePainter` (cheeks, brows, mouth, tear), `ZakioRenderer`.
- `…/fx/zakio_fx.dart` — `ZakioFxFrame`, `ZakioFx` (hash, twinkle path, blur-free soft light, flat cloud).
- `…/moves/` — `ZakioWave`, `ZakioCelebrate`, `ZakioSad`, `ZakioWalk`, `ZakioMoveKit`, `ZakioMoves` (registry, `all`).
- `lib/mascot_lab_main.dart` + `lib/dev/mascot_lab/` — developer-only preview app on the app's themes (not reachable from `lib/main.dart`).

## Data & state
No backend data, no Firebase, no cache, no persisted values. All state is in memory: each `ZakioController` owns its pose, the playing loop / one-shot, effect tails, blink and glance timers and springs; `ClickableWidget` owns its pressed offset.

## Important flows
1. **Launch:** native window in the light or night launch colour (following the phone) → Flutter's first frame on the matching theme background → no colour change.
2. **Press:** tap-down → haptic, face sinks onto the lip (150 ms) → tap-up / cancel → haptic, face rises → `onTap`. A null `onTap` disables both.
3. **Mascot frame:** ticker → `advance(dt)` → idle (breath, sway, glances) → loop (weight ramp) → one-shot → carry blend → blink → springs (arms, lean, turn, squash jiggle, gaze, antennae) → painter: floor shadow and back-light → move effects behind → far arm and legs → torso and badge → legs pointing at the camera → near arms → head (antennae, hood, face plate, cheeks, eyes, brows, mouth, tear) → move effects in front.
4. **Walk:** `loop(walkRight)` → turn and gait ramp in over 0.3 s (head leads) → cycles until `stop()` → ramp out over 0.3 s, turning back to the camera → the last dust puff finishes in the 0.45 s tail.
5. **Sleep:** in `lite` / reduced motion, when nothing moves the ticker stops and a timer wakes it for the next blink; `play` / `loop` wake it.

## Integrations & dependencies
No new packages. Flutter `CustomPainter`, `Ticker`, `HapticFeedback`, `AnnotatedRegion`. The engine is a port of sweetgathering's `lib/core/megz_figure/` (pose, controller, springs, curves, limb outline, effect pattern).

## Edge cases & failure handling
- A one-shot replaced mid-way blends out; replacing a loop blends too; re-starting a stopping loop resumes it.
- Frames longer than 50 ms are capped; springs sub-step at 1/240 s, so slow devices stay stable.
- Effects keep drawing after their move ends (`fxTail`) so a puff never vanishes mid-air.
- A mark turned edge-on (squeeze below 0.08) is skipped; everything on the face is clipped to the turned face plate.
- `ClickableWidget` disabled mid-press returns to raised.

## Security & permissions
None — presentation only.

## Localization
No new user-facing strings. The mascot lab's button labels are developer-only and untranslated. Every theme style works in Arabic (RTL) and English; Cairo covers both.

## Platform notes
- Android: launch colour `app_background` per mode (`values/`, `values-night/`); adaptive launcher icon (cream background + inset foreground) and legacy icons.
- iOS: `LaunchBackground` named colour (any / dark) in the launch storyboard; app icons without alpha. `flutter_launcher_icons` 0.14.4 rewrites `ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS` to `AppIcon` in `project.pbxproj` (a bug) — set it back to `YES` after each icon run.
- Web: the body background follows `prefers-color-scheme`; manifest colours and icons from the icon tool.
- Mascot preview: `flutter run -t lib/mascot_lab_main.dart` (no Firebase).

## Constraints, risks & tech debt
- **Deviations from the attachments:** the PDF labels the purple swatch "HEX 4698fc", but its RGB (96/16/149) and the SVG give `#601095` — used that. The logo draws Zakio a few degrees turned; the rig is symmetric and the turn channel reproduces the look. Colours not in the logo: the antenna-ball sheen, open-mouth inside and tongue, the soft back-light, twinkle and dust colours, the far-limb tone, `success` green. `primary` is the brand purple lifted for contrast on dark (the brand purple is the lip).
- The brand font (Aktiv Grotesk) is not bundled — licensed and no Arabic in the base family; to confirm.
- Not verified on a device yet: haptics, 60 fps on a mid-range Android, the walk crossing the screen in the lab, foot slide while crossing.
- A jump (celebrate), its confetti and the sad cloud paint above the 240 × 300 canvas: a screen must leave room above Zakio.
- Sad sits on the floor (the sheet's rock is not drawn).
- There is no in-app light / dark switch: the app follows the phone (`AppTheme.mode`).
- Review renders: `test/dev/zakio_mascot_review_test.dart` (skipped unless `REVIEW_OUT` is set; `THEME=dark` for the dark background). Tests: `test/presentation/widgets/zakio_mascot/zakio_mascot_test.dart`.
- Zakio is not placed on any real screen yet.
