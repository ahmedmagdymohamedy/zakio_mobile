# Introduction and First-Time Onboarding
_The first moments with Zakio: a living, branded splash that sends each parent to the right place, then four short animated pages that show what Zakio does for their child._

## Overview
A parent opening Zakio for the first time should feel, within seconds, that this is a premium, safe and joyful place for their child — and understand why it is good for the child's mind before they are asked to create an account. The splash greets them with Zakio himself dropping in above the ZAKIO name while the app decides where they belong; first-timers then meet four pages, each a little animated world where Zakio shows one promise (welcome, brain strengthening, adaptive level, parent insight), and finish on one clear "Get Started". Returning parents skip straight past it.

## Who it's for
- **First-time parent** — just installed the app; sees the splash and the four introduction pages.
- **Returning parent, signed out** — has seen the introduction on this phone; the splash sends them to sign-in.
- **Signed-in parent** — the splash sends them straight to their home (the children list).
- **The product team** — learns from the introduction's events where parents lose interest.

## User stories

### US-01: Splash screen and intelligent routing
**As a** parent opening the app, **I want** a smooth branded splash while the app works out where I belong, **so that** I land in the right place without a jarring flash.
**Acceptance criteria:**
- The splash shows the Zakio logo centred on the app's background — the brand cream, or the night colour when the phone is in dark mode — the same colour as the phone's own launch screen, so nothing flashes.
- The logo is alive: Zakio drops in from above, lands with a happy squash, a puff of dust and gold twinkles, then the ZAKIO letters pop up one by one beneath him.
- The splash stays at least 2 seconds, then fades into the next screen.
- First launch on this phone → the introduction (page 1).
- The introduction was finished before but nobody is signed in → sign-in.
- A parent is signed in → their home (the children list), even if this phone never showed the introduction.
- With the phone set to reduce motion, Zakio and the letters simply stand there.

### US-02: Page 1 — the hook (welcome and emotion)
**As a** first-time parent, **I want** an emotionally engaging welcome, **so that** I immediately feel Zakio is a premium, safe and joyful place.
**Acceptance criteria:**
- A little world: Zakio stands on a soft island under drifting clouds while balloons in the brand's colours float up and bob, flowers pop up and twinkles sparkle; he waves hello — only that, no jump for joy — and waves again every few seconds while the parent reads.
- Headline "Welcome to Zakio!" and subtitle "Where fun meets learning in a safe environment."
- The shared controls of US-06.

### US-03: Page 2 — the core value (brain strengthening)
**As a** first-time parent, **I want** to see how the app strengthens my child's brain, **so that** I understand the value behind the games.
**Acceptance criteria:**
- Cognitive growth, shown: four chunky puzzle pieces fly in from the corners while Zakio scratches his head and thinks; on his "aha!" they snap together over his head with a burst of twinkles, a warm glow and little idea rays; soft logic shapes float behind. It repeats while the parent reads.
- Headline "Supercharge Their Mind" and subtitle "Scientifically designed games that build logic, memory, and problem-solving skills."
- The shared controls of US-06.

### US-04: Page 3 — adaptive learning
**As a** first-time parent, **I want** to learn that the app adapts to my child's level, **so that** I trust it won't be boring or frustrating.
**Acceptance criteria:**
- Growth, level by level: three chunky steps rise in the reading direction; Zakio hops up them one at a time, each step's star lights up as he lands, and he celebrates on the top step and stays there (he never goes back down to climb again; coming back to the page plays the climb again); level-up arrows float up beside the top.
- Headline "Grows With Your Child" and subtitle "Smart placement tests ensure your child always plays at the perfect difficulty level."
- The shared controls of US-06.

### US-05: Page 4 — parental control and the call to action
**As a** first-time parent, **I want** to know I can follow my child's progress, **so that** I feel in control before creating an account.
**Acceptance criteria:**
- A parent's progress card fills up beside Zakio: a child's name line, bars growing one after another, a line climbing over them and a gold star popping on the corner; Zakio points at it, then cheers when the star pops.
- Headline "Track Every Milestone" and subtitle "Get detailed insights into their cognitive growth and celebrate their wins."
- "Next" grows into a full-width, prominent "Get Started" button, with a gentle vibration as it appears; Skip fades away.
- "Get Started" finishes the introduction for good on this phone and goes to sign-in.

### US-06: Navigation and gestures
**As a** parent going through the introduction, **I want** clear controls, **so that** I can move at my own pace or skip it.
**Acceptance criteria:**
- Swiping moves between pages, anywhere on the screen — Zakio glides from one little world to the next as the page turns, still facing the parent (he does not walk), and the worlds cross-fade.
- Dots at the bottom show how many pages there are and which one is shown (a screen reader says "Page 2 of 4").
- "Skip" sits at the top corner on pages 1–3 (top right in English, top left in Arabic) and goes straight to sign-in, finishing the introduction for good.
- "Next" sits at the bottom corner on pages 1–3 (bottom right in English, bottom left in Arabic) and turns to the next page.
- The phone's back gesture on pages 2–4 goes back one page; on page 1 it leaves the app.
- Arabic reads right to left: the pages, the controls and the little worlds are all mirrored (Zakio himself is never flipped).
- "Next" and "Get Started" press down with a vibration like every button in the app (Skip is a plain text link); a second tap on Skip or "Get Started" does nothing.

### US-07: Analytics and drop-off tracking
**As a** product manager, **I want** the introduction's behaviour recorded behind the scenes, **so that** I can see where parents lose interest.
**Acceptance criteria:**
- An event each time a page comes into view, with its number (1–4).
- The time spent on each page, recorded when the parent leaves it (by swiping, Next, Skip or "Get Started"); time with the app in the background is not counted.
- An event when Skip is tapped, with the page it was tapped on.
- An event when "Get Started" is tapped.
- No personal data in any event.

### US-08: Calm background music
**As a** first-time parent, **I want** soft music under the introduction, **so that** it feels warm and premium without pulling my attention from the words.
**Acceptance criteria:**
- A light, cheerful little tune plays quietly under the four pages — playful, not sleepy, never pushy — and loops if the parent lingers.
- It rises slowly when the introduction opens and falls away slowly when it ends (Skip, "Get Started", or leaving with the back gesture) — never a sudden start or cut.
- It pauses the moment the app leaves the screen (home button, switching to another app) and rises again softly when the parent comes back. Whether a phone call answered from a banner (the app still on screen) pauses it on Android is to confirm.
- A music key at the top corner opposite Skip turns it off and on; the choice is remembered on this phone.
- It never stops the parent's own audio (it plays alongside), and on iPhone the silent switch silences it.

## Business rules & constraints
- **The introduction is shown once per phone** — the first time the app opens. It counts as done when the parent taps Skip or "Get Started"; closing the app halfway shows it again next time. It is not reset when a parent signs out.
- **The splash never lasts less than 2 seconds**, and it decides without waiting on the internet.
- **A signed-in parent always goes home**, whatever this phone remembers about the introduction.
- **Sign-in and the parent's home are not built yet:** for now both are replaced by a temporary "Coming soon" screen, with a button to watch the introduction again (see Not built yet).
- **Music** is a free piece with no credit required ("Happy Vibes" by Ruskerdax, public domain), played at a low level; it plays only in the introduction, only on phones.
- **Copy** is the examples given in the user story; the Arabic is the team's own translation, in Modern Standard Arabic like all of the app's Arabic (owner, 2026-12-04); its wording is still to confirm.
- The introduction is part of the **parent zone**: readable text, familiar patterns.

## Success metrics
- Share of first-time parents who reach "Get Started" vs. Skip, and on which page they skip.
- Drop-off per page (viewed but never left by a forward move) and median time per page.
- No visible flash between the phone's launch screen, the splash and the first page.

## Dependencies & relationships
- **Branding and Theme** — the look (light and dark), the buttons, and Zakio with his animations and little worlds.
- **Authentication** — where Skip, "Get Started" and a returning signed-out parent go (not built yet).
- **Parent Dashboard & Children List** — where a signed-in parent goes (not built yet).
- **Parent Welcome Survey** — follows a new account, after this feature (not built yet).

## Out of scope / non-goals
- Creating an account or signing in.
- Choosing the app's language inside the introduction (it follows the phone).
- Showing the introduction again from settings.

## Not built yet
- **Sign-in and the parent's home** as destinations (US-01 conditions B and C, Skip and "Get Started"): they lead to a temporary "Coming soon" screen until Authentication and the Parent Dashboard & Children List are built. Nobody can be signed in yet, so condition C cannot happen today. (`init_user_story.md`, US-01, US-05, US-06)
- **Sending the analytics events to an analytics service** (US-07): the events are prepared and named, but no service receives them yet — which one to use is to confirm (a children's app: store rules for families and kids limit third-party analytics). (`init_user_story.md`, US-07)
- **Soft "pop" sounds on swipe** (suggestion; the background music and its mute key are built). (`init_user_story.md`, "Improvisations & Suggestions")
- **Preparing the sign-in connection while the parent reads** (suggestion) — waits for sign-in to exist. (`init_user_story.md`, "Improvisations & Suggestions")

## Sources
- The owner (2026-12-03) — calm background music for the introduction that never takes attention, fading in and out, paused when the app leaves the screen; not sleepy (the first, slow piano track was turned down).
- `attachments/init_user_story.md` — Epic 1: the splash and its routing, the four intro pages, navigation and gestures, the analytics requirement, and the suggestions (sound, haptics, pre-fetching).
