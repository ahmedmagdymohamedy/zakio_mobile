### Epic 12: Loyalty — Part 2 (Reminders, Welcome Week & Weekly Report)

_Part 1 (the card "Loyalty") holds the description, the Engagement Principles and Stories 1–7: the Daily Streak, the Streak screen and sharing._

#### Phase 3: Reminders & Notifications

**8. User Story: Rules for Every Notification** **As a** parent, **I want** few, useful, clear notifications, **so that** they help me instead of annoying me.

- **Acceptance Criteria (AC):**
  - **Spoken to the parent**, not the child — the parent reads them.
  - **Always named:** each one carries the child's name, since one phone may hold several children.
  - **Only when needed:** reminders and Zakio Tips go out only on a day when at least one child hasn't finished today's lesson. A finished lesson cancels that child's remaining reminders for the day.
  - **Merged:** children due at the same time share one notification ("Ahmed and Mariam haven't lit today's flame yet").
  - **Quiet hours:** only between **9:00 and 20:00** phone time; the one exception is the Countdown (Story 10).
  - **Daily cap:** at most **4** a day per phone, all kinds together.
  - **Fresh wording:** rotating texts in the app's language, never the same words day after day.
  - **Honest:** while a child still has a freeze, no text says the streak will be lost.
  - **Safe tap:** in Child Mode, a tap opens the Child Sandbox as it was — never skipping the Parent Gate (Epic 6).
  - _Dev Note:_ local notifications planned on the phone — no server push, no cost — except the iPhone Countdown (Story 10), the birthday greeting (Epic 13) and the new-friend notification (Epic 15). The cap keeps the plan within the iPhone's limit of 64.

**9. User Story: Reminder 1 — At the Usual Time** **As a** parent, **I want** a reminder at the time my child usually learns, **so that** the lesson fits our routine.

- **Acceptance Criteria (AC):**
  - Planned **24 hours after** the child last lit their flame (that day's first lesson), so it comes at their usual learning time.
  - Outside the quiet hours it moves to the nearest allowed time (a lesson at 23:00 is reminded at 20:00 the next day). A preferred time set by the parent (Story 13) wins.
  - Sent only if the child hasn't finished a lesson today: "It's Ahmed's Zakio time! 5 minutes keeps his 12-day flame burning."

**10. User Story: Reminder 2 — The Countdown (Last Call)** **As a** parent, **I want** a last call with a countdown before the day ends, **so that** my child's streak doesn't slip by accident.

- **Acceptance Criteria (AC):**
  - Sent when **2 hours** are left in the child's day (22:00 phone time), only if no lesson was finished today.
  - **Countdown:** a live timer counting down to midnight — on Android inside the notification, on iPhone as a Live Activity on the lock screen.
  - **Picture:** Zakio cross and impatient — arms crossed, tapping his foot — cute and cartoon-like, never scary.
  - **Text:** time is running out ("2 hours left! Ahmed's 12-day streak ends at midnight."); with a freeze left, it says a freeze will be used instead.
  - _Dev Note:_ the picture is drawn from the in-app Zakio (a new "impatient" pose). On Android a few minutes' delay is fine (no exact-alarm permission); the timer still ends at midnight. An iPhone app cannot start a Live Activity by itself while closed, so the iPhone Countdown is started by a push from the server (iPhone software 17.2 and newer). Older iPhones get a normal notification stating the time left.

**11. User Story: Zakio Tips (General Notifications)** **As a** business, **I want** to remind parents why learning with Zakio matters, **so that** they keep the daily habit.

- **Acceptance Criteria (AC):**
  - At most **2 a day** per phone, inside the daily cap and the "only when needed" rule.
  - Zakio's benefits and how daily learning helps the child grow ("Ten minutes a day builds a habit that lasts. Ahmed's next lesson is ready.").
  - Spaced apart from the reminders. The parent can turn Tips off (Story 13).

**12. User Story: Easing Off When the App Is Not Opened** **As a** parent who stopped opening the app, **I want** reminders to slow down and stop, **so that** Zakio never feels like spam.

- **Acceptance Criteria (AC):**
  - Each app use plans the next **14 days**, fewer the longer the app stays closed: days 1–2 the normal plan (Reminder 1, the Countdown, up to 2 Tips); days 3–7 one reminder a day; days 8–14 one every 3 days; after that nothing.
  - Opening the app starts the plan over.

**13. User Story: Notification Permission & Parent Controls** **As a** parent, **I want** to be asked about reminders at a moment that makes sense, and to control them, **so that** I stay in charge.

- **Acceptance Criteria (AC):**
  - **When and how:** the explain-first screen of Epic 5 (Story 11), right after the first child is added — never at first launch. Only "Turn on reminders" opens the phone's permission dialog (iPhone, Android 13+), which the iPhone shows only once.
  - **If declined:** no nagging; the reminder settings show a gentle "Reminders are off" card that opens the phone's settings.
  - **Parent controls** (Settings, parent zone): reminders on/off per child, an optional preferred time per child, and Zakio Tips on/off.

#### Phase 4: Welcome Week & Weekly Parent Report

**14. User Story: Welcome Week** **As a** new child, **I want** a gift every day of my first week, **so that** I want to come back tomorrow.

- **Acceptance Criteria (AC):**
  - Each child gets one Welcome Week: their first **7 days** from the day they are added. 7 wrapped gifts, one per day; day 7's is bigger.
  - That day's first lesson opens that day's gift through the Mystery Box reveal (Epic 11).
  - A day with no lesson leaves its gift wrapped — no sad message; the next day's gift is still there to win. After day 7 the Welcome Week disappears.
  - **Reward order after a lesson:** End Lesson sequence (Epic 9), then a milestone (Story 5), then the Welcome Week gift — one at a time.
  - _To confirm:_ what each gift holds (Zak Coins, items) and its tier.

**15. User Story: Weekly Parent Report** **As a** parent, **I want** a short weekly report on each child, **so that** I see their progress and know Zakio is worth it.

- **Acceptance Criteria (AC):**
  - Part of each child's report: a **"This Week"** section in the child's expanded card on the Parent Dashboard (Epic 4), not a separate screen.
  - Covers the league week, Saturday to Friday (Epic 10): lessons and days played out of 7; the streak with frozen days; **screen time** (time in Child Mode, a bar per day and the total); EXP, Zak Coins and the league result; the skill that grew most, in positive words.
  - **Notification:** Saturday morning (inside the quiet hours and cap), naming the children whose week is ready ("Ahmed's week in Zakio is ready — see how he grew!"). A tap opens that child's report (Story 8, Safe tap).
  - A child who didn't play that week gets no notification; their section warmly invites them back.
  - Past weeks stay available to compare. _To confirm:_ how many are kept.
  - _Dev Note:_ the notification is planned ahead, so its text never holds the week's numbers; the report counts them when opened.

#### Values the Team Can Change Without an Update (Remote Config, both parts)

- Streak Freezes: the cap (4), the recharge days (20) and the Shop price in Zak Coins.
- Earn-Back Challenge: the window (3 days) and the extra lessons (2).
- The milestone list (3, 7, 14, 30, 50, 100, 365).
- Notifications: the quiet hours (9:00–20:00), the Countdown lead (2 hours), the daily cap (4), Tips per day (2) and the easing-off plan.
- The Welcome Week length (7 days).

#### Dependencies (both parts)

- **Epic 4 (Parent Dashboard):** the flame and up to 4 freezes on each child's card; the milestone banner, sharing from the parent zone, and the "This Week" report.
- **Epic 5 (Add New Child):** the reminders permission screen after the first child (Story 13).
- **Epic 6 (Mode Transition & Security):** the Parent Gate before sharing; releasing the lock and locking again after it; the Safe tap.
- **Epic 7 (Lessons Track):** the flame in the Home top bar opens the Streak screen.
- **Epic 9 (End Lesson):** the +1 flame animation; milestone and Welcome Week rewards come after it.
- **Epic 10 (Rank):** the Saturday-to-Friday week of the report.
- **Epic 11 (Mystery Box):** reveals milestone and Welcome Week rewards.
- **Epic 14 (Shop):** sells Streak Freezes up to the cap and keeps the first items cheap.
- **Epic 16 (Get Premium Plan):** decides the streak when the free trial ends.

#### Not in This Epic

- A weekly goal or daily tasks (considered and dropped by the owner).
- One child playing on several devices.
- A QR code or link on the share card.
- Hearts or lives.
- **Not decided yet:** what happens to the streak when the free trial ends without a subscription (decided with Epic 16).
