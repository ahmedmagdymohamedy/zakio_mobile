### Epic 11: Mystery Box & Loot Reveal Flow

**Description:** This epic handles the universal "Mystery Box" reward sequence. It can be triggered from multiple places (Rank promotions, Chapter completions, Daily tasks). The flow relies heavily on anticipation, haptic feedback, a multi-tap interaction mechanic, and tier-based visual celebrations to maximize the child's excitement before returning them to their previous screen.

#### Phase 1: Initialization & Anticipation

1. **User Story: Dynamic Box Tier Loading & Calm UI** **As a** system, **I want** to load a specific box type on a clean, distraction-free background based on the reward's value, **so that** the child focuses entirely on the upcoming surprise.

- **Acceptance Criteria (AC):**
  - Upon triggering the reward flow, transition to a new screen with a solid, calming, dark-toned background (e.g., deep blue or soft purple) with NO other UI elements.
  - Render the correct 3D/2D asset in the center of the screen based on the awarded tier:
    - **Tier 1 (Common):** An Explorer’s Cloth Pouch (كيس قماش).
    - **Tier 2 (Rare):** A colorful Explorer’s Backpack (حقيبة ظهر).
    - **Tier 3 (Epic):** A Magical Floating Treasure Chest (صندوق كنز سحري يطفو).
  - Disable any device back-button or swipe-to-go-back gestures to prevent accidental exits.

1. **User Story: The Haptic Heartbeat (Micro-interaction)** **As a** child, **I want** to see and feel the box moving before I touch it, **so that** I feel like there is something alive and exciting inside.

- **Acceptance Criteria (AC):**
  - While waiting for the user to interact, the box plays a continuous "Heartbeat" animation (a subtle scale up and down every 1.5 seconds).
  - Synchronize the visual heartbeat with a very light, low-intensity haptic vibration (Thump... Thump) on supported devices.

#### Phase 2: The Opening Mechanic

1. **User Story: The 3-Tap Anticipation Builder** **As a** child, **I want** to tap the box multiple times to force it open, **so that** I feel I am actively unlocking the mystery rather than just watching a video.

- **Acceptance Criteria (AC):**
  - The box requires exactly **3 taps** to open.
  - **Tap 1:** The box scales up slightly (110%), emits a faint inner glow, plays a "creak/stretch" sound, and triggers a medium haptic vibration.
  - **Tap 2:** The box scales up more (120%), the glow becomes much brighter, plays a higher-pitched sound, and triggers a strong haptic vibration. The box begins to shake violently.

1. **User Story: The Climax & Silhouette Reveal** **As a** child, **I want** to see a blinding flash and a shadow of my reward on the 3rd tap, **so that** my curiosity peaks right before I see what I won.

- **Acceptance Criteria (AC):**
  - **Tap 3:** Trigger a full-screen white flash (blinding effect) for 0.2 seconds, accompanied by a heavy haptic "Boom".
  - The box asset disappears completely.
  - In the center of the screen, display a pure black **Silhouette (Shadow)** of the actual reward item.
  - Hold this silhouette state for exactly 1.0 second in total silence to build massive suspense.

#### Phase 3: The Celebration & Reward Transfer

1. **User Story: Tier-Dynamic Celebration & Full Reveal** **As a** child, **I want** the shadow to turn into my colorful reward with a massive celebration, **so that** I feel a huge sense of victory.

- **Acceptance Criteria (AC):**
  - After the 1-second silhouette delay, the shadow instantly transforms into the fully colored, high-resolution reward asset.
  - Trigger a visual and audio celebration based on the Box Tier:
    - **Tier 1 (Pouch):** Pastel confetti bursts, joyful "Pop/Yay!" sound effect.
    - **Tier 2 (Backpack):** Golden sparks, energetic leveling-up sound.
    - **Tier 3 (Epic Chest):** The background dims dramatically, a massive "Screen Shake" effect occurs, heavy golden rays of light shoot from behind the reward, and an epic orchestral fanfare plays.

1. **User Story: Coin Reward Animation & Temporary HUD** **As a** system, **I want** to visually transfer earned Zak Coins from the center of the screen to the user's wallet, **so that** the child understands the value is being saved to their account.

- **Acceptance Criteria (AC):**
  - _Condition:_ If the revealed reward is Zak Coins.
  - Reveal a temporary HUD (Heads-Up Display) at the top of the screen showing the child's current total Zak Coin balance.
  - Generate multiple small coin icons that physically animate (fly up) from the center reward graphic to the top HUD wallet icon.
  - As the flying coins hit the wallet, play a satisfying "cha-ching" sound, and rapidly count up the numbers in the HUD to reflect the new total.
  - Fade out the top HUD 2 seconds after the counting stops.

#### Phase 4: Dismissal & Return

1. **User Story: Tap-to-Dismiss UX Hint & Safe Exit** **As a** child, **I want** a clear hint on how to leave this screen once the celebration is over, **so that** I can go back to my game easily.

- **Acceptance Criteria (AC):**
  - Wait 2.5 seconds after the "Full Reveal" animation finishes.
  - Smoothly fade in a pulsing, semi-transparent text at the bottom of the screen: _"Tap anywhere to continue"_ (اضغط في أي مكان للمتابعة).
  - Re-enable screen interactions.
  - A single tap anywhere on the screen immediately closes the Mystery Box Flow modal.
  - The system flawlessly returns the user to the exact screen and state they were in before the flow was triggered (e.g., Rank Dashboard or Chapter Checkpoint).
