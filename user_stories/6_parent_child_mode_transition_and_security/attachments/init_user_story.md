### Epic 5: Parent-Child Mode Transition & Security (The Sandbox)

**Description:** This epic handles the secure transition from the Parent Dashboard to the Child's Play Space. It ensures the child is locked within a safe, distraction-free environment and requires strict authentication to return to the parent's administrative controls.

#### 1. User Story: The Hand-off Screen (Preparing the Session)

**As a** parent tapping "Let's Develop More", **I want** to see a preparation screen before the game starts, **so that** I can set rules for the session and safely hand the device to my child.

- **Acceptance Criteria (AC):**
  - Triggered when the parent taps the CTA to start a child's session.
  - **UI Elements:** Display a beautiful, full-screen animation (e.g., the Zakio mascot holding out a hand or preparing a backpack).
  - **Primary Text:** "Ready for an adventure! Please hand the device to [Child's Name]."
  - **Session Timer (Suggestion 2):** Display a dropdown or slider allowing the parent to set a time limit (e.g., 15 mins, 30 mins, Unlimited). Default is Unlimited.
  - **Action Button:** A massive, child-friendly "START" button.
  - **Automatic App Lock (Suggestion 1):** When the parent taps "START", the app locks the device to Zakio by itself (Android Screen Pinning / iOS Guided Access), so the child cannot leave the app.
    - **Platform Note — Android:** The app turns Screen Pinning on by itself; the phone shows its own one-tap confirmation, which the parent accepts before handing the device over.
    - **Platform Note — iPhone:** Apple lets an app start Guided Access by itself only on school- or company-managed (MDM-supervised) devices. On a family iPhone the parent must turn it on (triple-click the side button); the app checks whether Guided Access is on.
  - **Fallback — Security Lock Tutorial:** If the automatic lock fails or is not allowed (the parent declines the Android confirmation, or a family iPhone without Guided Access), open a bottom sheet with quick instructions on enabling iOS Guided Access or Android Screen Pinning. A small link below the start button, _"How to lock your phone to this app?"_, opens the same bottom sheet at any time.
  - **Release:** When the parent passes the "Exit to Parent" gate (Story 3), the app releases the lock it set.

#### 2. User Story: The Child Sandbox Environment (Restricted Navigation)

**As a** child playing in the app, **I want** to only see my game map, rankings, shop and profile, **so that** I don't get distracted by complicated parent settings.

- **Acceptance Criteria (AC):**
  - Once the "START" button is pressed, the app enters "Child Mode".
  - **Bottom Navigation Bar (Child Only):** A new, playful bottom navigation bar appears specifically for the child. It contains ONLY:
    - **Home** (The main lesson map/track). Every game lives inside the lessons — there is no separate play tab.
    - **Rank** (Leaderboard, Epic 10).
    - **Shop** (Spending Zak Coins, Epic 14).
    - **Profile** (My Room: their avatar, room and trophies, Epic 13).
  - There is absolutely NO access to Parent Settings, Subscription plans, or other children's profiles from these tabs.

#### 3. User Story: The "Exit to Parent" Gatekeeper Screen

**As a** system, **I want** to require a secure PIN when someone attempts to leave the Child Mode, **so that** the child cannot accidentally or intentionally access the Parent Dashboard.

- **Acceptance Criteria (AC):**
  - **Trigger:** Display a subtle, locked icon (e.g., a padlock or a "Parents" icon) in the top corner of the Child Sandbox.
  - When tapped, transition to a strictly formatted PIN-pad screen.
  - **UI Restraints:** The screen must look very "boring" and corporate, removing all child-friendly animations to discourage the child from playing with it.
  - **Authentication:** The parent must enter the 4-digit Parent PIN (configured during onboarding or in settings).
  - **Biometric Support (Suggestion 3):** Automatically prompt Face ID / Touch ID when this screen opens for a frictionless parent experience.
  - **Success:** Route to the Parent Dashboard.
  - **Failure:** Vibrate the phone and shake the PIN dots. After 3 failed attempts, freeze the pad for 30 seconds.

#### 4. User Story: Smart Background Resume (Suggestion 5)

**As a** parent, **I want** the app to remember it is in "Child Mode" even if the app is minimized or the phone is locked, **so that** my child cannot bypass the security just by closing and reopening the app.

- **Acceptance Criteria (AC):**
  - If the app goes to the background (OS level) while in Child Mode, save the session state locally.
  - When the app is brought back to the foreground (resumed), it MUST launch directly back into the Child Sandbox.
  - If the app is completely force-closed (killed from RAM) and reopened, it must prompt the user with the Parent PIN screen immediately before showing any dashboard, OR automatically open to the last active child's profile if a session was ongoing.

#### 5. User Story: Time's Up Screen (Session Limit Reached)

**As a** parent, **I want** the app to gracefully stop my child from playing when their daily time limit is reached, **so that** I don't have to be the "bad guy" telling them to stop.

- **Acceptance Criteria (AC):**
  - Triggered when the timer set in the Hand-off Screen reaches zero.
  - **UI Elements:** The current lesson finishes gracefully (do not cut them off mid-sentence). After the lesson ends, display a full-screen graphic of the Zakio mascot sleeping in a bed.
  - **Text:** "Great job today! Zakio needs to rest his brain now. See you tomorrow!"
  - The child cannot bypass this screen.
  - The only available action is the "Parents Only" padlock icon in the corner, which requires the PIN to unlock the app or extend the time.


#### 6. User Story: Age Rules (Growing Up)

**As a** parent of an older child, **I want** my child to do some things alone once they are old enough, **so that** Zakio grows with them and I'm not needed for everything.

- **Acceptance Criteria (AC):**
  - Zakio starts with children aged 3–6 and will grow up to 18. At launch no action unlocks; the rules are ready so that growing needs no rebuild.
  - **One list, one place:** every action that needs a parent today has one entry here, with the age from which the child does it alone. Other epics point to this list and never state an age. A new parent-only action in any epic adds one entry; nothing else changes.
    - Sharing the streak card from the child zone (Epic 12, Story 7) — alone from **13**.
    - Sharing the room picture from the child zone (Epic 13, Story 18) — alone from **13**.
    - Putting a real photo in a frame (Epic 13, Story 8) — alone from **13**.
    - Managing friends: inviting, accepting, removing (Epic 15, Story 5) — alone from **13**.
  - **The age** comes from the date of birth (Epic 5), counted on the trusted time (Epic 12, Story 2), so moving the phone's clock changes nothing. The server checks it at the moment of the action.
  - **Countries:** each action has one default age. A country gets its own age only when the team adds it to an exception list; every other country uses the default.
  - **Unlocked:** the action shows in the child zone without the padlock or the Parent Gate. Nothing else changes: Child Mode and the "Exit to Parent" gate stay.
  - **The parent stays in charge:**
    - when a child reaches an action's age, the child's card on the Parent Dashboard (Epic 4) shows a one-time banner: "Ahmed is 13 — he can now share and manage his friends by himself";
    - the child's settings then show a **"Still needs me"** switch for each unlocked action, to keep it with the parent;
    - a parent can make an action stricter than the list, never looser.
  - **Between two children:** each child follows their own age. An action that involves two children, such as a friendship, still needs the younger child's parent.
  - **Never unlocked by age:** leaving Child Mode for the parent zone, the parent's settings, deleting a child or the account, and anything with real money (Epic 16).
  - Every age and every country exception is changed from Remote Config, without an app update.
