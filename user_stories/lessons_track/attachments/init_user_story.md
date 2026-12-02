### Epic 8: Child Home Track (The Educational Map)

**Description:** This epic covers the primary learning interface for the child. It is a clean, vertical, bottom-to-top progressive map divided into Educational Levels (Years/Grades) and Chapters (Weeks). It enforces a structured learning path while allowing simple revision of past lessons.

#### 1. User Story: The Child Heads-Up Display (App Bar)

**As a** child playing the app, **I want** to see my current status, resources, and progress at the top of the screen, **so that** I know exactly what Level I am in and what rewards I currently hold.

- **Acceptance Criteria (AC):**
  - The Top App Bar is fixed and does not disappear when scrolling the map.
  - **Greeting & Level:** Display a simple, warm greeting (e.g., "Hi, [Child Name]!") alongside their current Educational Level (e.g., "Level 1: Kindergarten" or "Level 3: Primary").
  - **Hearts Indicator:** Display a Heart icon with the text "5/5" (Starting state).
  - **Currency & Progress:** Display the total accumulated **Zak Points** (Coin icon) and total **EXP** (Star icon).
  - **Daily Streak:** Display the Streak Flame icon (Gray if today's lesson is pending, bright orange if completed).
  - **UI Constraint:** The design must be clean, flat, and highly readable, avoiding overwhelming particle effects.

#### 2. User Story: The Vertical Learning Track Structure

**As a** system, **I want** to display the curriculum as a bottom-to-top path divided into 52 Chapters per Level, **so that** the child has a clear, linear educational journey that maps to a full academic year.

- **Acceptance Criteria (AC):**
  - The map scrolls vertically, starting from the bottom (Lesson 1) moving upwards.
  - **Chapters Grouping:** The path is visually segmented into 52 distinct sections (Let's label them "Chapters" for a clean educational feel). Each Chapter contains a set number of Lesson Nodes.
  - **Auto-Focus:** When the child opens the Home tab, the camera must automatically snap to and center on the "Current Active Node", ensuring they never have to search for their next lesson regardless of how far they advance.

#### 3. User Story: Track Node States & Interactions

**As a** child, **I want** to easily distinguish between lessons I have finished, the lesson I need to play now, and lessons I cannot play yet, **so that** I understand my boundaries and progress.

- **Acceptance Criteria (AC):**
  - **Current Active Node:** The next unplayed lesson on the track. It must have a subtle, continuous pulsing animation to draw attention.
  - **Locked Future Nodes:** All lessons above the active node. They are grayed out and feature a small padlock icon. Tapping them triggers a gentle "Shake" animation and does nothing else.
  - **Completed Past Nodes:** All lessons below the active node. They are fully colored. Tapping them allows the child to replay the lesson.

#### 4. User Story: Lesson Preview (The Bottom Sheet)

**As a** child, **I want** to tap an active or completed lesson and see what I am going to learn and earn before I start, **so that** I am mentally prepared for the subject.

- **Acceptance Criteria (AC):**
  - Tapping an Active or Completed node triggers a clean Bottom Sheet modal to slide up.
  - **Subject Focus:** The sheet explicitly states the educational subject of the lesson using an icon and simple text (e.g., 🧮 Mathematics, 📖 Reading, 🔬 Science).
  - **Rewards Display (Active Node):** If it is a new lesson, display the potential rewards prominently: "+50 EXP" and "+20 Zak Points".
  - **Rewards Display (Replay/Past Node):** If the child is replaying a completed lesson, the system must enforce the revision rule: Display "+ EXP" but explicitly show "0 Zak Points" (e.g., a Zak Point icon with a strikethrough or zero value).
  - **Call to Action:** A large, highly visible primary button labeled "Play" or "Start Lesson". Tapping this transitions the app into the actual gameplay/question UI.

#### 5. User Story: The Chapter Checkpoint Milestone

**As a** child, **I want** the final lesson of a Chapter to look special, **so that** I feel a sense of major accomplishment when I finish a full section (week) of learning.

- **Acceptance Criteria (AC):**
  - The last node of every Chapter (e.g., Node 5, if a chapter has 5 lessons) is visually distinct from standard lesson nodes (e.g., designed as a larger milestone marker, a book, or a small castle).
  - Upon successfully completing this specific Checkpoint Node, trigger a brief, rewarding screen stating "Chapter Complete!".
  - Award a unique visual "Badge" to the child, which is silently added to their "My Room" inventory.
