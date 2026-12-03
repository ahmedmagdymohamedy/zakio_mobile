### Epic 9: End Lesson Actions & Reward Sequence

**Description:** This epic covers the post-lesson screen where the child receives their immediate feedback and rewards. The screen relies on a highly satisfying, sequential animation flow (starting empty and building up) to deliver dopamine hits without overwhelming the child with complex data.

**Timing:** The steps below run in this order, one after another. The exact delays and durations are decided during implementation, not in this epic.

#### 1. User Story: Initial State & Simple Completion Banner

**As a** child who just finished a lesson, **I want** to see a clean screen that tells me I passed, **so that** I have immediate closure before my rewards appear.

- **Acceptance Criteria (AC):**
  - Upon finishing the last question of a lesson, transition to a clean, empty screen with a solid or subtly glowing background.
  - **Step 1:** Drop in a simple, friendly text graphic or badge saying: "Congratulations!" or "Lesson Complete!" (تهانينا!).
  - There is NO academic progress bar shown here (Academic progress is only visible on the main map).
  - The screen locks user interaction (touches are disabled) until the full reward animation sequence finishes, preventing the child from accidentally skipping their rewards.

#### 2. User Story: The Daily Streak Sequence

**As a** system, **I want** to animate the Daily Streak flame immediately after the completion banner, **so that** the child feels proud of their consistency.

- **Acceptance Criteria (AC):**
  - **Step 2:** A grayed-out Flame icon appears in the center of the screen.
  - **Logic Check:** The system checks if this is the _first_ lesson completed today.
  - _If Yes:_ The flame bursts into bright orange, plays a fiery sound effect, and the number below it increments by +1 (e.g., from 3 to 4).
  - _If No (Streak already achieved today):_ The flame not appear already lit

#### 3. User Story: The EXP & Effort Progress Sequence

**As a** child, **I want** to see my effort points (EXP) fill up my player level bar, **so that** I am rewarded for my time spent learning, regardless of my academic track.

- **Acceptance Criteria (AC):**
  - **Step 3:** The EXP Progress Bar appears below the Streak Flame.
  - A text pops up showing the earned EXP (e.g., "+50 EXP").
  - The progress bar visually fills up smoothly based on the earned amount.
  - **Dev Note:**  this EXP represents the _Player Level_ (time/effort based), NOT the academic curriculum level.

#### 4. User Story: The Player Level-Up Interrupt (Edge Case)

**As a** child, **I want** a special celebration if my EXP bar fills up completely, **so that** I feel a major sense of achievement for my long-term effort.

- **Acceptance Criteria (AC):**
  - If the added EXP causes the progress bar to reach 100%, trigger the **Level-Up Interrupt**.
  - Pause the standard sequence.
  - Display an exciting full-screen animation (confetti, bursting stars) and a prominent text: "Level Up! You are now Level [X]!"
  - Grant a bonus reward (e.g., "+100 Bonus Zak Coins").
  - After a short celebration, the screen settles back to continue the standard reward sequence.

#### 5. User Story: The Zak Points Sequence (New vs. Revision)

**As a** system, **I want** to award Zak Points based on whether the lesson was new or a revision, **so that** the child is heavily incentivized to progress forward, but still rewarded slightly for practicing.

- **Acceptance Criteria (AC):**
  - **Step 4:** The Zak Points reward appears below the EXP bar.
  - **First-Time Completion Logic:** If the child beat this lesson for the first time, display large, shiny Gold Coins raining down with the text "+ [Full Amount] Zak Coins".
  - **Revision/Practice Logic:** If the child is replaying an already completed lesson, display smaller, Silver Coins (or a different visual style) with the text "+ [1/4 Amount] Practice Bonus".
  - The coins visually fly into a total balance counter at the top of the screen.

#### 6. User Story: The Post-Reward CTAs (Call to Actions)

**As a** child, **I want** clear buttons to either keep playing or go back to my map, **so that** I can easily decide what to do next without getting stuck.

- **Acceptance Criteria (AC):**
  - **Step 5 (Sequence Complete):** Unlock screen interactions.
  - Fade in two action buttons at the bottom of the screen.
  - **Primary CTA:** A massive, pulsing button labeled "Next Lesson" (الدرس التالي). Tapping this bypasses the map and instantly loads the next active node in the curriculum.
  - **Secondary CTA:** A smaller, less prominent button labeled "Back to Map" (العودة للخريطة). Tapping this returns the child to the Home Track tab.

---

This flow ensures the child is locked into a highly rewarding, visually satisfying loop that celebrates their effort and naturally pushes them toward the "Next Lesson" button.
