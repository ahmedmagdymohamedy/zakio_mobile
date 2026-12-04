# Introduction and First-Time Onboarding — Technical
_The splash with its start routing, the four-page introduction on one shared Zakio stage, its drop-off analytics seam, and the temporary hand-off screen that stands in for sign-in._

## How it works
**Splash.** `MyApp`'s home is `SplashScreen`. Its `SplashCubit` resolves where the app opens the moment it is created — `StartDestination.resolve` (a pure function) from two phone-only reads, `SharedPreferencesManager.hasSeenIntro()` and `AuthManager.isSignedIn` — then waits out whatever is left of `AppConstants.splashMinDuration` (2 s, measured from the start) and emits the destination. A `BlocListener` replaces the splash with a fade route (`AppRouter.pushReplacement(…, transition: AppRouteTransition.fade)`): `introduction` → `IntroScreen`; `authentication` and `home` → `ComingSoonScreen` for now. The splash's body is `SplashLogo`: a 1.5 s `AnimationController` drops a `ZakioMascot` from two mascot-heights above its place with an ease-in (gravity) curve over `ZakioLand.fallSeconds` while `ZakioMoves.land` plays on it (touch-down squash, dust, gold twinkles, ta-da), and drives `ZakioWordmark`'s letter-by-letter reveal from 36 % of the entrance. The splash background is the theme's `background`, the same colour as the native launch screens (Android `app_background`, iOS `LaunchBackground`), so there is no colour change. With reduced motion the entrance jumps to its end and no move plays.

**Introduction.** `IntroScreen` provides an `IntroCubit` and builds `_IntroView`. The four pages are data (`IntroPages.all`: a `ZakioScene` plus title and subtitle keys). Layout, top to bottom: a 48-px bar with `IntroSkipButton` at the end corner; a region where **one** `ZakioStage` (all four scenes, bottom-aligned) sits **behind** a transparent `PageView` whose pages carry only the words (`IntroPageText`, padded down by the stage's height, scrollable for large text) — so a swipe anywhere, on Zakio too, turns the page; then `IntroControls` (dots + action button). The `PageController`'s position is mirrored into a `ValueNotifier<double>` that the stage reads: between pages the scenes cross-fade and slide (70 design units of parallax) and Zakio is carried from one scene's spot to the next facing the camera — no walk loop (owner); when the page settles, only that scene's clock runs and its cues play (welcome: wave only; puzzle: think; steps: hop, hop, celebrate — once, `repeats` false, then he holds on the top step; progress: point/celebrate). Stage height: 72 % of the region, capped at 1.5× a scene's height at this width, and always leaving the words at least 150 px (never less than 55 %).

`IntroControls` shows `PageDots` and an `AppButton` inside an `AnimatedContainer`/`AnimatedAlign`: a 140-px "Next" at the bottom end corner on pages 1–3 that grows (ease-out-back, 300 ms) into a full-width "Get Started" on page 4. Skip fades out and ignores taps on page 4 and while finishing. Next animates the `PageController` (380 ms, ease-in-out-cubic). A `PopScope` lets the back gesture leave only from page 1; elsewhere it turns back one page. `BlocListener`s give a `HapticFeedback.mediumImpact` when the last page arrives and replace the intro with `ComingSoonScreen` once the cubit reports `isFinished`.

`IntroCubit` holds the page, the double-tap guard (`isFinishing`) and the analytics: it logs `intro_screen_viewed` on start and on every page change, times each page with a `Stopwatch` that an `AppLifecycleListener` pauses while the app is hidden, logs `intro_screen_time` whenever the parent leaves a page, `intro_skipped` (with the page) or `intro_get_started`, then saves the intro flag and emits `isFinished`. Page changes after finishing are ignored.

**Music.** `IntroCubit` asks `AudioManager.playMusic(AppMusic.introduction)` when it is created, and `stopMusic()` when the parent finishes (Skip / "Get Started") or when it closes unfinished (the back gesture on page 1). `AudioManager` (one app-wide `AudioPlayer`, loop mode, asset `assets/audio/music/intro_music.m4a` through an `AudioCache` with no prefix) fades the volume with a 40 ms timer on an ease-in-out curve: in to `AppConstants.musicVolume` (0.3) over `musicFadeIn` (2.5 s), out over `musicFadeOut` (1.5 s) then `stop()` (the next start is from the top). One `AppLifecycleListener`, created in `AudioManager.init()` for the app's life, pauses at once on hide and fades back in over `musicResumeFadeIn` (1.2 s) on show. Every change bumps a generation counter, so a slower, older start or fade gives way (a start that finishes while the app is hidden pauses again). The audio session is set once in `init()`: iOS `ambient` (follows the silent switch, mixes with other audio), Android music/media with no audio focus (plays alongside other apps). Not on the web or desktop (`Utils.isMobileApp`). `IntroMusicButton` (top start corner, an `AppIconButton` with a note / crossed-out note) calls `IntroCubit.toggleMusic`, which flips `IntroState.isMusicMuted` and `AudioManager.setMusicMuted` (persisted; mute fades out over 0.5 s and pauses, unmute resumes over 1.2 s).

**Hand-off.** `ComingSoonScreen` (TEMPORARY) shows `ZakioStage(scenes: [ZakioScenes.welcome])`, "Coming soon", a line saying sign-in is next, and a secondary button that replaces it with a fresh `IntroScreen`.

## Key components
- `lib/presentation/pages/splash/view/splash_screen.dart` — `SplashScreen`: cubit, listener, fade hand-over.
- `lib/presentation/pages/splash/cubit/splash_cubit.dart`, `cubit/state/splash_state.dart` (freezed: `destination`), `cubit/start_destination.dart` — `StartDestination` and its pure `resolve`.
- `lib/presentation/pages/splash/widgets/splash_logo.dart` — `SplashLogo` (drop, land, letters).
- `lib/presentation/pages/intro/view/intro_screen.dart` — `IntroScreen` / `_IntroView`: page controller, stage behind pages, back gesture, haptic, hand-off.
- `lib/presentation/pages/intro/cubit/intro_cubit.dart`, `cubit/state/intro_state.dart` (freezed: `page`, `isFinishing`, `isFinished`; `isLastPage`).
- `lib/presentation/pages/intro/intro_pages.dart` — `IntroPage`, `IntroPages` (order, scenes, keys).
- `lib/presentation/pages/intro/widgets/` — `IntroPageText`, `IntroSkipButton`, `IntroControls`.
- `lib/presentation/pages/coming_soon/view/coming_soon_screen.dart` — TEMPORARY stand-in for sign-in and home.
- `lib/presentation/widgets/page_dots.dart` — `PageDots` (shared).
- `lib/presentation/widgets/zakio_wordmark/` — `ZakioWordmark` + generated letter paths (shared; Branding and Theme).
- `lib/presentation/widgets/zakio_scenes/` — `ZakioStage`, the four scenes used here (shared; Branding and Theme).
- `lib/core/managers/audio_manager.dart` — `AudioManager` (music: fades, loop, background pause, mute) and `AppMusic`.
- `lib/presentation/pages/intro/widgets/intro_music_button.dart` — `IntroMusicButton`; `lib/presentation/widgets/app_icon_button.dart` — `AppIconButton` (shared).
- `assets/audio/music/intro_music.m4a` — the track ("Happy Vibes", 45.4 s loop, levelled to −21 dBFS RMS, AAC 96 kbps, 0.5 MB); `assets/audio/SOURCES.md` — its source, licence and changes.
- `lib/core/managers/analytics_manager.dart` — `AnalyticsManager`: the intro events (debug log only for now).
- `lib/data/firebase/managers/auth_manager.dart` — `AuthManager.isSignedIn` (always false until sign-in exists).
- `lib/core/managers/shared_preferences_manager.dart` — `hasSeenIntro()`, `setIntroSeen()`.
- `lib/core/resources/app_routes.dart` — `AppRouteTransition` (`slide`, `fade`).
- `lib/core/resources/app_constants.dart` — `splashMinDuration`, `fadeRouteDuration`, `introPageTurnDuration`, `introControlsDuration`, `pageDotsDuration`.

## Data & state
- **`intro_seen`** (SharedPreferences bool, key private to `SharedPreferencesManager`) — **device-scoped**, the only persisted value. Written once on Skip / "Get Started"; never cleared on sign-out (it is not user data). A failed write is caught, logged and reported as `false`; the parent moves on and would see the intro again next launch.
- **`music_muted`** (SharedPreferences bool, private to `SharedPreferencesManager`) — device-scoped, the parent's music choice; read when an introduction starts.
- **Session** — `AuthManager.isSignedIn`, read from the phone only (no network); a constant `false` today.
- **In memory** — `SplashState.destination`; `IntroState` (page, finishing flags); the page position notifier and the stage's scene clocks. The cubits are the single owners.
- **Backend reads** — none. No Firebase call, no cache, no listener; nothing billed. When sign-in exists, the session check stays on the device (ladder step 1).

## Important flows
1. **Launch:** native launch screen (cream / night) → `SplashScreen` on the same colour → Zakio drops and lands, letters pop → after ≥ 2 s, fade to the destination.
2. **Routing:** signed in → home (today `ComingSoonScreen`); else intro seen → sign-in (today `ComingSoonScreen`); else → `IntroScreen`.
3. **Introduction:** page 1 viewed → swipe / Next / back move between pages (each change logs time on the old page and a view of the new) → page 4: haptic, "Get Started" → `intro_screen_time` + `intro_get_started` → save `intro_seen` → `ComingSoonScreen`.
4. **Skip (pages 1–3):** `intro_screen_time` + `intro_skipped(page)` → save `intro_seen` → `ComingSoonScreen`.
5. **Stage while swiping:** page position changes → scenes cross-fade + parallax, Zakio's spot lerps between scenes (ease-in-out), with no walk → the incoming scene's entrance plays as soon as it shows → settled: its cycle clock runs from where it was (both clocks reset only after it has left the screen) and its cues play on the shared controller; a scene that does not repeat (steps) stops its clock at the end of its story and holds that moment.

## Integrations & dependencies
- **`audioplayers` ^6.8.1** (new, the owner asked for music): playback with loop, volume and the iOS / Android audio-session settings. Only `AudioManager` imports it.
- `flutter_bloc`, `freezed`, `easy_localization`, `shared_preferences` (through its manager), Flutter `PageView`, `PopScope`, `AppLifecycleListener`, `HapticFeedback`.
- Branding and Theme: `AppTheme` (`AppThemeColors.logo` added for the wordmark), `AppButton`, `ZakioMascot`, the moves `land`, `wave`, `celebrate`, `think`, `hopRight`/`hopLeft`, `pointRight`/`pointLeft`, and the scenes `welcome`, `puzzle`, `steps`, `progress`.

## Edge cases & failure handling
- **App killed mid-intro:** the flag is not saved, so the intro shows again from page 1.
- **Double taps:** `isFinishing` ignores a second Skip / "Get Started"; the button shows its spinner while saving.
- **Back gesture:** handled per page; on page 1 it pops the route (the app closes, the splash is already gone).
- **Backgrounded mid-page:** the page timer pauses while hidden.
- **Reduced motion:** the splash shows its final frame; the stage shows each scene's poster frame and Zakio drops to `lite`.
- **Large text / small phones:** the words scroll inside their area; checked at 320 × 568 with 1.3× Arabic text.
- **Offline:** nothing here uses the network.
- **Music:** fails quietly (logged) if the player can't start; the intro is never blocked by it. Muted, it never starts. Pressing home mid-fade still pauses at once; a start that completes after the flow ended or the app left is brought back in line. Without `AudioManager.init()` (tests) every music call is a no-op; `AudioManager.debugUse` runs it on a stand-in `MusicPlayer`.
- **Calls on Android:** with no audio focus, a call answered from a banner (the app never leaves the screen) may not pause the music — to confirm on a phone; requesting focus would instead pause the parent's own audio.

## Security & permissions
Everything here is reachable signed out. No personal data is read, stored or logged — the analytics events carry only page numbers and seconds.

## Localization
Keys (English and Arabic in `assets/translations/`): `app_name`, `page_of` (shared), `intro_skip`, `intro_next`, `get_started`, `intro_welcome_title` / `_subtitle`, `intro_mind_title` / `_subtitle`, `intro_adaptive_title` / `_subtitle`, `intro_progress_title` / `_subtitle`, `coming_soon_title`, `coming_soon_subtitle`, `coming_soon_replay_intro`, `music_mute`, `music_unmute` (the music key's screen-reader labels). English copy is the story's examples; the Arabic is ours, in Modern Standard Arabic (`design_guidelines.md` §3b; wording to confirm). Right-to-left: Skip and Next use directional alignment (top-end / bottom-end), the `PageView` and the dots follow the text direction, and `ZakioStage` mirrors the scenes (cues swap to their mirrored moves — hop and point the other way); the wordmark is never mirrored.

## Platform notes
- Portrait only (app-wide). Haptics on Android and iOS; no-op on the web.
- Music: iOS ambient session (silent switch silences it); Android media stream without audio focus; none on the web / desktop.
- Android back gesture via `PopScope`.
- **iOS simulator build currently fails** before this feature's code: the Swift Package Manager integration generates a plugin package for iOS 13 while the Firebase packages need iOS 15 (the Runner target is already 15.0). Not changed here — to fix separately.
- Review renders (never committed): `REVIEW_OUT=<dir> LANG_CODE=en|ar THEME=dark SCALE=1.3 WIDTH=320 HEIGHT=568 flutter test test/dev/intro_review_test.dart` renders splash → four pages → hand-off at phone size with the real Cairo font.

## Constraints, risks & tech debt
- **`ComingSoonScreen` is temporary** — delete it and route to sign-in / home when `2_authentication` / `4_parent_dashboard_and_children_list` land; its "watch the introduction again" re-logs intro analytics.
- **Analytics go nowhere yet** — `AnalyticsManager` only writes the debug log; choosing a service (and its families / kids-category settings) is the owner's call.
- `AuthManager.isSignedIn` is a constant `false`; the splash's route to home is tested only through `StartDestination.resolve`.
- Not built from the suggestions: pop sounds on swipe, pre-connecting for sign-in.
- The loop point of the AAC file may have a tiny gap (encoder padding); the source MP3's leading silence was trimmed for a clean loop.
- The track (0.5 MB) is also in the web build's assets, though the web page never plays it (fetched only on request, so no Hosting traffic unless asked for).
- Music not yet heard on a phone (no working device here); fades, pause on home and the silent switch need a check on Android and iPhone.
- Not verified on a physical device yet (60 fps with the stage, haptics); verified with widget tests and review renders.
- Tests: `test/core/managers/audio_manager_test.dart` (fake clock + stand-in player: fade-in from silence without jumps, instant pause on home — also mid-fade — and soft return, fade-out from the current level then stop, mute / unmute, muted never starts), `test/presentation/pages/splash/start_destination_test.dart`, `test/presentation/pages/intro/intro_cubit_test.dart`, `test/presentation/pages/intro/intro_screen_test.dart` (one test per language — easy_localization keeps a language's loaded files between tests; also the music key's screen-reader label and tap).
