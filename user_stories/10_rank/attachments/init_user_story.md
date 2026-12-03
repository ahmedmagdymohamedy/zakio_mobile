### Epic 10: Zakio Leagues (Weekly Leaderboard & Rank Progression)

**Description:** This epic covers the "Rank" tab, introducing a weekly micro-league system. It ensures a positive, safe competitive environment by grouping exactly 30 players of the _same_ rank together. It includes the weekly reset status screen, the horizontal progression track of animal tiers, and the dynamic leaderboard zones.

**League Week:** The week runs from **Saturday to Friday**; the weekly reset happens at the start of every Saturday (the exact reset time and time zone are to confirm).

#### Phase 1: The Weekly Status Screen (Saturday Reveal)

1. **User Story: Status Screen Trigger & Initialization** **As a** system, **I want** to intercept the user the first time they open the Rank tab after a weekly reset (Saturday), **so that** I can show them the results of their previous week's effort before they see the new leaderboard.

- **Acceptance Criteria (AC):**
  - Trigger this full-screen modal only once per week upon entering the Rank tab.
  - The screen starts completely blank/clean to prepare for a sequential animation flow.
  - User interaction (touches/swipes) is disabled until the sequence completes.

1. **User Story: Placement & Highlight Stat Animation** **As a** child, **I want** to see where I finished and a cool fact about my effort, **so that** I feel proud of exactly what I accomplished.

- **Acceptance Criteria (AC):**
  - **Step 1:** The screen drops in the Avatar and Name of the child, flanked by the Avatar of the player who finished 1 spot above them and 1 spot below them (e.g., "You finished between Omar and Ali!").
  - **Step 2:** Display a "Highlight Stat" card with a fun animation. (e.g., _"You answered 45 questions!"_ or _"You earned 1,200 EXP!"_).

1. **User Story: Progression Result & Transition** **As a** child, **I want** to see if I leveled up to a new animal rank and get my Mystery Box, **so that** I can claim my reward and start the new week.

- **Acceptance Criteria (AC):**
  - **Step 3 (The Result):** Based on the backend logic, display one of three large, animated graphics:
    - _Promotion:_ "You advanced to the [New Animal] League!" (Upward green arrows).
    - _Safe:_ "You defended your spot in the [Current Animal] League!" (Shield icon).
    - _Demotion:_ "You are resting in the [Lower Animal] League to train harder!" (Gentle downward blue arrows - frame it positively).
  - **Step 4 (Motivational Quote):** Display a short, encouraging text (e.g., "Ready to be a champion this week?").
  - **Step 5 (Mystery Box):** Drop in a visual of the earned Mystery Box (Golden, Silver, or Wooden based on rank). _Note: Opening logic is handled in the Mystery Box Epic._
  - **Step 6:** Display a primary CTA button: "Explore New Group!". Tapping this closes the status screen and reveals the main Rank tab.

#### Phase 2: The League Dashboard (Main Tab)

1. **User Story: The Horizontal Animal Rank Track** **As a** child, **I want** to see a horizontal timeline of all the animal leagues at the top of the screen, **so that** I know exactly how far I have progressed and what the ultimate goal is.

- **Acceptance Criteria (AC):**
  - Display a horizontally scrollable UI component at the very top.
  - The track contains 10 distinct animal icons: Chicks 🐣, Rabbits 🐰, Turtles 🐢, Cats 🐱, Dogs 🐶, Monkeys 🐵, Foxes 🦊, Tigers 🐯, Lions 🦁, Dragons 🐲.
  - **Visual States:**
    - _Current Rank:_ Placed in the center, brightly glowing, and pulsing slightly.
    - _Past Ranks (Completed):_ Fully colored but static.
    - _Future Ranks (Locked):_ Desaturated (Black & White) with a small padlock icon.

1. **User Story: The Season Timer & Urgency UI** **As a** child, **I want** to know how much time is left before the week ends, **so that** I can play more if I am about to lose my rank.

- **Acceptance Criteria (AC):**
  - Display a countdown timer just below the Animal Rank Track (e.g., "Time Left: 3 Days, 4 Hours").
  - **Normal State:** The timer is a calm color (e.g., light blue or gray).
  - **Urgency State:** When the timer reaches < 24 Hours, it turns bright orange, pulses gently, and displays a small animated hourglass or flame icon next to it to create an exciting "last chance" feeling.

1. **User Story: The 30-Player Leaderboard & Zones** **As a** child, **I want** to see a list of my 30 competitors divided into clear colored zones, **so that** I know if I am winning, safe, or losing.

- **Acceptance Criteria (AC):**
  - Display a vertical list of exactly 30 players. **Data Rule:** All 30 players MUST possess the exact same current Animal Rank.
  - The list is sorted descending by the "Weekly EXP" gathered.
  - **Zone Formatting:**
    - **Promotion Zone (Top):** Surrounded by a glowing Green/Gold border. Title: "Promotion Zone".
    - **Safe Zone (Middle):** Surrounded by a calming Blue border. Title: "Safe Zone".
    - **Demotion Zone (Bottom):** Surrounded by a solid Gray/Red border. Title: "Demotion Zone".
  - The child's own row is permanently highlighted (e.g., a yellow background) so they can spot themselves instantly.

1. **User Story: Zone Balancing Logic (Anti-Frustration)** **As a** system, **I want** to dynamically adjust the size of the zones based on the current league, **so that** beginners are never demoted, and higher ranks remain highly competitive.

- **Acceptance Criteria (AC):**
  - **Beginner Leagues (Chicks 🐣, Rabbits 🐰, Turtles 🐢):** The Demotion Zone is completely REMOVED. The list only has a large Promotion Zone (e.g., Top 15) and a Safe Zone (Bottom 15).
  - **Mid/High Leagues (Cats 🐱 to Lions 🦁):** Introduce a small Demotion Zone (e.g., Bottom 5), which gradually increases in size as the rank gets higher, while the Promotion Zone shrinks.
  - **Apex League (Dragons 🐲):** High stakes. Small Promotion/Retention Zone, massive Demotion Zone.

1. **User Story: Effort Rules (Zero-EXP & Inactive Players)** **As a** system, **I want** promotion to require real effort during the week, **so that** no child moves up without playing, and groups where nobody played never push their members up.

- **Acceptance Criteria (AC):**
  - **No Promotion Without Effort:** A child who ends the week with 0 Weekly EXP is never promoted, even if they finish inside the Promotion Zone.
  - **Zero EXP in the Promotion or Safe Zone:** The child stays in their current Animal League (Step 3 shows the _Safe_ result).
  - **Zero EXP in the Demotion Zone:** The child is demoted, like any other player in that zone.
  - **Inactive for the Whole Week:** A child who did not open Zakio at all during the week was never placed in a league group that week, so their Animal League stays exactly as it was.
  - _To confirm:_ what places a child in that week's group (opening the app, opening the Rank tab, or finishing a first lesson of the week).

1. **User Story: Player Row & The Direct Rival** **As a** child, **I want** to see the details of the other players and easily spot the person right above me, **so that** I know who my immediate target is.

- **Acceptance Criteria (AC):**
  - Each row displays: Player Rank Number (1-30), Avatar, First Name, and Total Weekly EXP.
  - **The Direct Rival Indicator:** The player exactly one rank above the current user (e.g., if the user is #12, player #11) receives a special visual badge next to their name, like a small Target 🎯 icon.
  - **Tap Action:** Tapping anywhere on a player's row triggers navigation to that specific user's "My Room" (handled in the Room Epic).
