---
trigger: always_on
---

# 🚨 MANDATORY: Zakio, the Mascot — Drawn in Code, Animated by Moves 🚨

> Zakio is drawn entirely in code with paths and animated live, like the Megz hero of
> sweetgathering — and goes further: he can **turn** away from the camera, layer animations,
> and carry his own props and particles. There is no sprite sheet and there never will be.
> Every animation is one small, pure "move" on a shared engine, so hundreds can be added
> without the core growing.
>
> Applies to anything under `lib/presentation/widgets/zakio_mascot/`, the mascot lab, and any
> screen that shows Zakio. Companion: `.ai/rules/design_guidelines.md`.

---

## 0. Who Zakio is

- **The look is the brand's:** `user_stories/branding_and_theme/attachments/zakio logo/full
  color character.svg` and the brand PDF — a purple hood with a lighter rim, a white face with
  an M-shaped top and a dark rim, two antennae with purple balls, big blue-violet eyes with
  glints, a gentle smile, lavender cheeks, a white chest badge with a blue-violet Z, short round
  arms and legs. Every number in `ZakioRig` is measured from that SVG; every colour in
  `ZakioPalette` names the SVG class it comes from. The body's silhouette (flipper arms, tall
  round legs, the arch between them) follows the logo's outline; the face plate and the eyes
  are drawn a little bigger than the logo's for cuteness (owner, 2026-11-28) — keep them so.
  The owner tried the cartoon look of `zakio_other_states.png` and rejected it (2026-11-28):
  don't switch to it again.
- **`zakio_other_states.png` is ideas, not the look:** states (relaxing, celebrating, sad,
  confused) and the props around them (hammock, confetti, sparkles, clouds, thought bubbles,
  gears, a question mark, a tear). Take the ideas; its outlines, cyan antenna balls and gold
  badge ring are **not** the brand look.
- **Very cute, always kind.** Big eyes, soft bouncy motion, follow-through everywhere. Never
  scary, never hurt for real, never mean. Sad is short and gentle and turns into
  encouragement.

## 1. Code, not images

- Every frame is drawn with paths in code through `ZakioMascot`. No sprite sheets, PNG or GIF
  frames, Lottie, Rive or video. The logo files are for the app icon and the stores only.
- **Flat brand style:** no outlines; per part a base, at most one hard-edged shade
  (`hoodShade`, toward the brand purple — never grey or black) and one light. Same-colour
  parts are told apart by that shade (a far limb in the far tone, a near limb's hard shadow on
  the body), never by an outline.
- Colours only from `ZakioPalette`. No text or letters drawn except the badge's Z. What depends
  on the background he stands on — his floor shadow and back-glow — comes from the theme
  (`AppThemeColors.mascotShadow` / `mascotGlow`), so he fits the light and the dark theme.
- He must read small: check 40, 64 and 96 px wide.

## 2. The engine — `lib/presentation/widgets/zakio_mascot/`

| Folder | What | Key pieces |
|--------|------|------------|
| `engine/` | Time → pose | `ZakioPose` (the channels), `ZakioController` (idle → loop → one-shot → blend-out → blinks → springs), `ZakioMove` (+ frame, run), `ZakioCurves` + `ZakioSpring` |
| `drawing/` | Pose → pixels | `ZakioMetrics` (the 240 × 300 design canvas), `ZakioPalette`, `ZakioRig` (measured shapes, built once), `ZakioLathe` (turning), `ZakioLimb`, the body / head / eye / face-marks painters, `ZakioRenderer` |
| `fx/` | Props and particles | `ZakioFxFrame` (world points of the body this frame), `ZakioFx` (hash, twinkle, soft light, flat cloud) |
| `moves/` | The animations | one file per move, `ZakioMoveKit` (shared helpers), the `ZakioMoves` registry |

The one entry point is `zakio_mascot.dart`:
`ZakioMascot(controller:, size:, life:)`, `controller.play(oneShot)`,
`controller.loop(loop)` / `controller.stop()`.

## 3. Turning — what makes Zakio more than Megz

- **`pose.turn`** (radians): 0 faces the camera, ±π/2 is a full profile, + turns his face
  toward the viewer's right. **Never make a second "side view" drawing — turn him.**
- The head and the body are **lathes** (`ZakioLathe`): their outline stays, while the marks on
  them — face, eyes, mouth, cheeks, badge — slide round and narrow; the far eye hides. The face
  sits inside the hood (`ZakioRig.faceLimit`), so from the side the hood's rim still frames it.
- **Limbs live in 3D:** `raise` lifts an arm out to the side, `swing` tips an arm or leg toward
  where he faces; the renderer sees them through the turn. A limb round the far side is drawn
  behind the body in the far tone; a near arm in front, with the logo's crease. Legs stay
  behind the body unless they point at the camera (sitting, knees up) — then they come in
  front of the body but under the badge, with an edge and soles that fade in, so nothing pops
  or gets cut. Keep a lifted foot low enough that it still shows below the body.
- `pose.headTurn` lets the head lead (or linger behind) a turn.

## 4. Adding an animation — the recipe

1. **The idea in one line:** what a child sees, and the feeling.
2. **One file**, `moves/zakio_<name>.dart`: `final class Zakio<Name> extends ZakioMove`, a
   `const` constructor, timings as `static const`.
3. **One-shot** (`seconds` set): every curve is 0 at both ends (`envelope`, `bump`, `hop`,
   `seg` windows), so it starts and ends exactly at rest. **Loop** (`seconds` null): scale
   everything by `f.weight` and repeat with a fixed cycle.
4. **Add, never assign:** write body channels with `+=`, so a loop and a one-shot layer (wave
   while walking). Write the face into `f.face` and its strength into `f.faceWeight` — eyes,
   lids (`lidTop`, `lidTilt`), brows, mouth, cheeks, `teary`; a rolling `tear` is copied, not
   blended. A one-shot that speaks to the child calls `ZakioMoveKit.faceTheChild` and uses
   `ZakioMoveKit.facingSide` for its arm, so it reads while he walks; one that needs the whole
   body (a jump, sitting) also calls `ZakioMoveKit.pauseLoop` first, so the walk's steps stop
   under it and resume after.
5. **Let the springs work:** don't animate the antennae — they follow the head (nudge them
   with `antennaPerk`); landings ask for `f.jiggle`. Keep wiggles away from the springs' own
   rhythm (arms ≈ 4.8 Hz, antennae ≈ 1.75 Hz) or they flap.
6. **Props and particles** in `paintBehind` / `paintFront`: pure functions of `fx.t`, particles
   hashed from their index — nothing stored. Place them from `ZakioFxFrame`'s points (hands,
   shoulders, feet, head top) or fixed spots round the canvas, never from guessed positions. At
   most 24 particles at once, each alive at most about 2 s, flat 1–2-tone shapes, colours in
   `ZakioPalette`; `fxTail` for effects that outlive the move. A jump or a prop may go above the
   canvas: leave room above him on screen.
7. **Register it:** one line in `ZakioMoves`, and in `ZakioMoves.all`.
8. **Check it** (§6) before calling it done.

## 5. Performance — hard rules

- One ticker per mascot; the painter repaints without a rebuild; each mascot has its own
  `RepaintBoundary`.
- Shapes are built once in `ZakioRig`; paints are `static final`; paths and point lists are
  reused. No new `Path`, `Paint`, `Shader`, list or closure per frame in paint.
- **No `saveLayer`, no `ImageFilter` or `MaskFilter` blur** — a soft glow is
  `ZakioFx.softLight`.
- `ZakioLife.lite` for small or repeated mascots (the ticker sleeps between blinks); reduced
  motion switches to it automatically.
- Target: 60 fps on a mid-range Android.

## 6. Checking a mascot change

- **Tests:** `test/presentation/widgets/zakio_mascot/zakio_mascot_test.dart` — every move in
  `ZakioMoves.all` must start and end at rest (one-shots) or repeat every cycle (loops).
- **Review renders** (look at them; never commit them):
  `REVIEW_OUT=<scratch dir> MODE=still|turns|film|frame MOVE=<name> [THEME=dark] flutter test test/dev/zakio_mascot_review_test.dart`
  — check him on the light (default) and the dark background.
- **On a phone:** `flutter run -t lib/mascot_lab_main.dart` — every move, walking across the
  screen, slow motion, small sizes.

---

## Self-check before saying "done"

- Is every new shape drawn in code, flat, in `ZakioPalette` colours, true to the logo?
- Is the move one file + one registry line, pure in time, at rest at both ends (or periodic)?
- Does it read at 40 px, and turned 60°? Does anything cover his face?
- Any new path, paint, list or closure, `saveLayer` or blur per frame?
- Cute and kind?
