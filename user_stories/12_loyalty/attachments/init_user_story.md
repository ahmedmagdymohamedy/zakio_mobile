### Epic 12: Loyalty (Daily Streak, Reminders, Welcome Week & Weekly Report)

**Description:** What makes a child love Zakio and come back every day, and keeps the parent involved: the Daily Streak and its Freezes, the Streak screen and its shareable card, the parent reminders, the Welcome Week gifts and the Weekly Parent Report. This epic sets the rules; other epics' screens that show them follow them.

**Naming:** In English the feature is the "Streak", counted in days ("5 days", "20 days"); the Arabic app calls it "Al-Hamasa" (Enthusiasm). The currency is Zak Coins.

#### Engagement Principles (apply to every story below)

- **Calm, Living Screens:** Every screen, parent's and child's, has illustrations and gentle animation (Zakio, his scenes, moving props), so it never feels empty. Motion is calm and soft — nothing flashing, loud or rushed — so both feel relaxed.
- **Kind, Never Guilty:** Inside the app the child is never punished or made to feel guilty; Zakio may look sad for a moment, then always encourages. Urgency ("the streak is about to end") is spoken only to the parent, in notifications.
- **Easy at the Start:** The first days are generous: Welcome Week gifts (Story 14), close early milestones (Story 5), cheap first Shop items with Zakio guiding the first purchase (Epic 14). Lessons stay easy enough never to bore — always (Epics 8 and 18).
- **Pictures Before Words:** In the child zone nothing here needs reading: icons, numbers, Zakio and sound carry the meaning.

#### Phase 1: The Daily Streak

**1. User Story: Counting the Streak** **As a** child, **I want** my streak to grow by one every day I finish a lesson, **so that** I feel proud of coming back every day.

- **Acceptance Criteria (AC):**
  - Every child has their own streak; a new child starts at **0**.
  - The first lesson ever sets it to **1**. Each new day with at least one finished lesson adds **+1**; more lessons that day add nothing more.
  - **Any finished lesson counts** — new or replayed. The placement test (Epic 5) does not.
  - **A day** is the phone's calendar day, midnight to midnight, in the phone's time zone.
  - Always visible: the flame in the Home top bar (Epic 7), which opens the Streak screen (Story 6), and on the child's card in the Parent Dashboard (Epic 4). The +1 moment is the End Lesson flame animation (Epic 9).
  - The streak belongs to the child's account, not the phone: it survives a reinstall or a new phone.

**2. User Story: Fair Clock (Phone Time Changes)** **As a** system, **I want** the streak to stay honest when the phone's date, time or time zone changes, **so that** nobody wins days by moving the clock, and nobody loses days by travelling.

- **Acceptance Criteria (AC):**
  - Moving the clock **back** cannot fill a missed day, count a day twice, give back a used freeze, reopen an Earn-Back window or open a missed Welcome Week gift.
  - Moving it **forward** cannot speed up freeze recharges, Welcome Week gifts, or anything else that waits for days.
  - Each lesson is stamped with a trusted time and the phone's time. If they disagree beyond a normal time-zone difference, the lesson still gives its coins and EXP but not the streak day; the flame just keeps waiting, with no scary message.
  - **Travelling** to another time zone neither breaks the streak nor adds a day.
  - **Offline:** the lesson counts at once by the phone's time and is checked against the trusted time when back online; a day that fails the check is quietly removed.
  - _Dev Note:_ The trusted time comes from the server; the method is decided at implementation.

**3. User Story: Streak Freezes** **As a** child, **I want** an ice cube to protect my streak when I miss a day, **so that** one busy day doesn't take away everything I built.

- **Acceptance Criteria (AC):**
  - Every new child starts with **4 Streak Freezes**, which is also the most a child can hold.
  - **Automatic use:** each whole day without a lesson uses one freeze by itself. A frozen day keeps the streak but does **not** add +1. A missed day with no freeze left breaks the streak (Story 4).
  - **Free recharge:** one freeze comes back every **20 days** (calendar days); the countdown runs only while the child holds fewer than 4.
  - **Shop:** freezes can also be bought with Zak Coins (Epic 14), never above 4; at 4 the item shows as full.
  - **Gentle notice:** after a freeze is used, the next opening shows a short happy Zakio moment: the ice kept the flame safe.
  - Shown as ice cubes (solid = available, outlined = used) on the Streak screen and the child's card in the Parent Dashboard (Epic 4).

**4. User Story: Losing the Streak & the Earn-Back Challenge** **As a** child, **I want** a kind way to win my streak back after it breaks, **so that** I don't give up.

- **Acceptance Criteria (AC):**
  - A broken streak shows **0**; the old number is kept for the Earn-Back Challenge.
  - **Kind moment:** at the next opening the flame goes out softly, Zakio looks sad for a moment, then cheers up: "Let's light a new flame!" Never a harsh sound, a red cross or a scary picture.
  - **Earn-Back Challenge:** for **3 days** after the break, the Streak screen offers a challenge: finish **2 extra lessons** (lessons after a day's first lesson) to bring the old streak back.
  - A new streak counts meanwhile. When the challenge is done, the old streak is added back to it (an old 20 and a new 2 become 22), and the missed day shows as frozen.
  - If the 3 days pass, the challenge disappears quietly and the old streak is gone.
  - _To confirm:_ how often the Earn-Back Challenge can be used (e.g., once a month), so freezes keep their value.

**5. User Story: Streak Milestones** **As a** child, **I want** a big celebration when my streak reaches a special number, **so that** the number feels valuable.

- **Acceptance Criteria (AC):**
  - Milestones: **3, 7, 14, 30, 50, 100 and 365 days** — the early ones close together so the first celebrations come fast.
  - Reaching one adds, after the End Lesson sequence (Epic 9), a special Zakio animation with the number, then a Mystery Box (Epic 11); bigger milestones give a higher tier.
  - **Parent suggestion:** the next time the parent opens the Parent Dashboard, a small banner on that child's card suggests sharing the milestone card (Story 7); once per milestone, dismissible.
  - _To confirm:_ the box tier of each milestone.

#### Phase 2: The Streak Screen & Sharing

**6. User Story: The Streak Screen** **As a** child, **I want** a screen that shows my flame, my week and my ice cubes, **so that** I see my effort at a glance.

- **Acceptance Criteria (AC):**
  - Opened from the flame in the Home top bar (Epic 7); part of the child zone.
  - **The Flame:** a big animated flame with the number and unit ("12 days"). Zakio beside it: happy when today's lesson is done, calmly waiting by a grey flame when not.
  - **The Last 7 Days:** a row ending today; each day is **flame** (lesson), **ice** (freeze used) or **empty** (no lesson, e.g., before the streak began). Today is highlighted, grey until its lesson is done.
  - **Freezes:** four ice-cube slots and a small filling ring toward the next free freeze.
  - **Next Milestone:** a short path to the next milestone, ending in a box.
  - **Earn-Back Challenge:** a card with two lesson slots, only while one is open (Story 4).
  - **Welcome Week:** the 7 gifts, during the child's first week (Story 14).
  - **Share:** a share button with a small padlock, because it needs a parent (Story 7).
  - **Empty state:** at 0, an unlit flame and Zakio inviting the child to light it with a lesson.

**7. User Story: Sharing the Streak Card** **As a** parent, **I want** to share my child's streak as a beautiful picture, **so that** I can celebrate them with family and friends.

- **Acceptance Criteria (AC):**
  - **The Card:** the big streak number and unit, Zakio celebrating, the child's avatar and first name, and a small, tasteful Zakio logo at the bottom. No QR code or link, nothing else about the child. In the app's language.
  - **From the child zone:** Share first opens the Parent Gate (Epic 6: PIN or Face ID / Touch ID), until the child reaches the age for sharing alone (Epic 6, Age Rules). Once passed, the app releases its lock, shows the card and opens the phone's share sheet.
  - **Back to the child:** when sharing ends, the app returns to the Streak screen in Child Mode and locks the device to Zakio again by itself (Epic 6 Automatic App Lock, with its Android confirmation and iPhone fallback).
  - **From the parent zone:** the parent can share any child's card from the Parent Dashboard (Epic 4) or the milestone banner (Story 5), with no gate.
  - _To confirm:_ the card's shape (square, or tall for stories).
  - _Dev Note:_ the card is drawn from the in-app Zakio drawing — no stored image files.

_Continued in the card "Loyalty — Part 2": reminders and notifications, Welcome Week, the Weekly Parent Report, tunable values, dependencies and what is not in this epic (Stories 8–15)._
