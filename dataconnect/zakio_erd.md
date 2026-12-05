# Zakio — Database ERD (SQL Connect)

The planned tables of Zakio's SQL Connect database (Data Connect over Cloud SQL Postgres),
drawn from the init user stories of epics 2–7 and 9–14 (2026-12-05). It is a **design to
review**, not a schema yet: `schema/schema.gql` is still empty, and every table below is
written there only when its feature is built. When an epic changes what it keeps, this file
changes with it.

**How to see the drawings in VS Code:** open this file and press `Cmd+Shift+V` (or
`Cmd+K V` for a side-by-side preview). It needs the extension *Markdown Preview Mermaid
Support* (`bierner.markdown-mermaid`). Hover a drawing for its zoom buttons, or hold
`Option` (Alt) and scroll to zoom, `Option` + drag to move. Every drawing starts with the same
few `config` lines: they keep it on a white card, so its lines stay clear in VS Code's dark
theme too.

## How to read it

| Mark | Means |
|------|-------|
| `PK` / `FK` / `UK` | Primary key / a relation to another table / unique |
| Solid line `──` | **Belongs to:** the row lives inside its owner and is deleted with it (a child's rows go when the child is deleted, a parent's when the account is deleted) |
| Dashed line `- -` | **Points to:** a reference to a row that lives on its own (a lesson, an item, a week) |
| `\|\|` · `o\|` · `\|{` · `o{` | Exactly one · zero or one · one or more · zero or more |
| Types | Data Connect types: `UUID`, `String`, `Int`, `Boolean`, `Date` (a calendar day), `Timestamp`, `Any` (JSON), `Int[]` (a list); other names are enums (listed below) |

Comments in the boxes say what a column is for; **"others see"** marks what other families'
children can see (the leaderboard and room visits); **"sensitive"** marks data to protect
especially.

---

## 1. The whole map

Every table and how they relate (columns are in the drawings that follow). `Child` is the
hub: almost everything a child does is kept under them.

```mermaid
---
config:
  theme: default
  themeCSS: "background-color: #ffffff !important; border-radius: 8px;"
  layout: elk
  elk:
    nodePlacementStrategy: NETWORK_SIMPLEX
---
erDiagram
  direction LR
  %% Family
  Parent ||--o{ Child : "has"
  Parent ||--o{ Device : "signs in on"
  Parent ||--o{ Subscription : "pays for"
  Parent ||--o| SurveyResponse : "answers"
  Child ||--|| Avatar : "looks like"
  Child }o..o| Lesson : "is at"
  Child }o..|| LeagueTier : "plays in"
  Child }o..o| Item : "saves for"

  %% Learning
  Grade ||--|{ Chapter : "has"
  Chapter ||--|{ Lesson : "has"
  Subject ||..o{ Lesson : "teaches"
  Child ||--o{ ChildSkill : "is measured in"
  Subject ||..o{ ChildSkill : "measures"
  Child ||--o{ PlaySession : "plays"
  Device ||..o{ PlaySession : "runs"
  Child ||--o{ LessonAttempt : "finishes"
  Lesson ||..o{ LessonAttempt : "is played in"
  PlaySession |o..o{ LessonAttempt : "contains"

  %% Placement test
  Child ||--o{ PlacementTest : "takes"
  PlacementTest ||--o{ BaselineAnswer : "starts from"
  BaselineQuestion ||..o{ BaselineAnswer : "is answered in"
  Subject ||..o{ BaselineQuestion : "checks"
  PlacementTest ||--o{ PlacementAnswer : "records"
  Question ||..o{ PlacementAnswer : "is asked in"
  Subject ||..o{ Question : "tests"

  %% Streak and the week
  Child ||--|| ChildStreak : "keeps"
  Child ||--o{ StreakDay : "lights"
  Child ||--o{ ChildWeek : "is reported in"
  Week ||..o{ ChildWeek : "covers"
  Subject |o..o{ ChildWeek : "grew most"

  %% Rank
  Week ||..o{ LeagueGroup : "groups"
  LeagueTier ||..o{ LeagueGroup : "ranks"
  LeagueGroup ||--|{ LeagueMembership : "has up to 30"
  Child ||--o{ LeagueMembership : "joins"
  Week ||..o{ LeagueMembership : "counts"

  %% Shop and room
  Collection ||--o{ Offer : "discounts"
  Collection |o..o{ Item : "groups"
  Child ||--o{ ChildItem : "owns"
  Item ||..o{ ChildItem : "is owned as"
  ChildItem ||--o| PlacedItem : "is placed as"
  Child ||--o{ PlacedItem : "arranges"
  Child ||--o{ Purchase : "makes"
  Item ||..o{ Purchase : "is bought in"
  Offer |o..o{ Purchase : "lowers"
  Child ||--o{ RoomHeart : "receives"
  Child ||--o{ RoomHeart : "gives"

  %% Coins and rewards
  Child ||--o{ CoinTransaction : "earns and spends"
  LessonAttempt |o..o| CoinTransaction : "pays"
  Purchase |o..o| CoinTransaction : "charges"
  RewardBox |o..o| CoinTransaction : "pays"
  Child ||--o{ RewardBox : "wins"
  Item |o..o{ RewardBox : "is won in"
  Week |o..o{ RewardBox : "league result"
  Chapter |o..o{ RewardBox : "chapter done"
  Child ||--o{ ParentGift : "receives"
  Parent ||..o{ ParentGift : "sends"
  Week ||..o{ ParentGift : "earns"
  Item ||..o{ ParentGift : "is given in"
  Child ||--o{ Trophy : "earns"
  Chapter |o..o{ Trophy : "badge"
  LeagueTier |o..o{ Trophy : "league trophy"
```

---

## 2. Family and account

The parent signs in (Firebase Auth); everything else hangs from their account. Children
have no sign-in of their own: Child Mode runs on the parent's session (Epics 2, 3, 4, 5, 6,
12, 13, 16).

```mermaid
---
config:
  theme: default
  themeCSS: "background-color: #ffffff !important; border-radius: 8px;"
---
erDiagram
  Parent ||--o{ Child : "has"
  Parent ||--o{ Device : "signs in on"
  Parent ||--o{ Subscription : "pays for"
  Parent ||--o| SurveyResponse : "answers"
  Child ||--|| Avatar : "looks like"
  Child }o..o| Lesson : "is at"
  Child }o..|| LeagueTier : "plays in"
  Child }o..o| Item : "saves for"

  Parent {
    String id PK "Firebase Auth uid"
    String fullName
    Date birthDate "18+ checked"
    ParentGender gender
    String religion "optional - sensitive"
    String email "optional for phone sign-in"
    String pinHash "Parent PIN, hashed - to confirm"
    Boolean tipsOn "Zakio Tips notifications"
    Timestamp createdAt
    Timestamp updatedAt
  }
  Device {
    UUID id PK
    String parentId FK
    Platform platform
    String timeZone "day and week edges"
    String locale "language of server texts"
    String pushToken "FCM - null if none"
    String liveActivityToken "iPhone Countdown push"
    String appVersion
    Timestamp lastSeenAt
  }
  Subscription {
    UUID id PK
    String parentId FK
    PlanStatus status "draft - Epic 16"
    Store store
    String productId
    String storeTransactionId UK "store receipt id"
    Timestamp startsAt
    Timestamp endsAt "renewal or expiry"
    Timestamp verifiedAt "last check with the store"
  }
  SurveyResponse {
    String parentId PK, FK "one per parent"
    HeardFrom heardFrom
    ParentGoal mainGoal
    DailyPlayTime dailyPlayTime
    Timestamp answeredAt
  }
  Child {
    UUID id PK
    String parentId FK
    String firstName "others see"
    Int birthYear "from the age entered"
    ChildGender gender
    Boolean visualNeeds "high contrast - sensitive"
    Boolean motorNeeds "large touch - sensitive"
    Boolean cognitiveDelay "sensitive"
    UUID currentLessonId FK "the active node"
    Int totalExp
    Int playerLevel "others see"
    Int coinBalance "sum of the coin record"
    String leagueTierCode FK "current animal league"
    UUID goalItemId FK "the Smart Goal"
    Boolean remindersOn
    Int reminderMinute "preferred time - null: usual"
    Int roomTourStep "first My Room visit"
    Int hearts "room hearts received"
    Int heartsSeen "for 3 new hearts"
    Timestamp createdAt "Welcome Week starts"
  }
  Avatar {
    UUID childId PK, FK "others see"
    ChildGender body "boy or girl"
    Int skinTone "1-6"
    Int hairStyle "1-8"
    Int hairColor "1-8"
    Int eyeShape "1-5"
    Int eyeColor "1-6"
    Int eyebrows "1-4"
    Int smile "1-4"
    Boolean freckles
    Int glasses "0 none, 1-4"
    Timestamp updatedAt
  }
```

- **Free plan = no active `Subscription`.** The Parent Dashboard's badge and the
  one-child limit read the latest row.
- **Child Mode lock state** (pinning, the running session, resume after a kill) stays on the
  phone; only the finished `PlaySession` reaches the database.

---

## 3. Curriculum and lessons

The learning map (Epic 7), the lessons a child finishes (Epics 9, 12) and the skills the
parent sees on the radar chart (Epics 4, 5).

```mermaid
---
config:
  theme: default
  themeCSS: "background-color: #ffffff !important; border-radius: 8px;"
---
erDiagram
  Grade ||--|{ Chapter : "has"
  Chapter ||--|{ Lesson : "has"
  Subject ||..o{ Lesson : "teaches"
  Child ||--o{ ChildSkill : "is measured in"
  Subject ||..o{ ChildSkill : "measures"
  Child ||--o{ PlaySession : "plays"
  Device ||..o{ PlaySession : "runs"
  Child ||--o{ LessonAttempt : "finishes"
  Lesson ||..o{ LessonAttempt : "is played in"
  PlaySession |o..o{ LessonAttempt : "contains"

  Grade {
    UUID id PK
    Int number UK "1, 2, 3 ..."
    String titleKey "e.g. Kindergarten"
  }
  Chapter {
    UUID id PK
    UUID gradeId FK
    Int number "1-52, unique in its grade"
  }
  Lesson {
    UUID id PK
    UUID chapterId FK
    Int position "order in its chapter"
    String subjectCode FK
    Boolean isCheckpoint "the chapter's last node"
    Int expReward
    Int coinReward "a replay pays a quarter"
  }
  Subject {
    String code PK "math, language, ..."
    String nameKey
    String icon
    Boolean onRadar "a dashboard radar axis"
  }
  ChildSkill {
    UUID childId PK, FK
    String subjectCode PK, FK
    Int level "skill ceiling"
    Int score "0-100 on the radar"
    Int weekStartScore "finds the skill that grew"
    Timestamp updatedAt
  }
  PlaySession {
    UUID id PK "made on the phone"
    UUID childId FK
    UUID deviceId FK
    Int timeLimitMinutes "null: unlimited"
    Timestamp startedAt
    Timestamp endedAt
    SessionEnd endReason
  }
  LessonAttempt {
    UUID id PK "made on the phone"
    UUID childId FK
    UUID lessonId FK
    UUID sessionId FK
    Boolean isReplay
    Int questions "answered in it"
    Int expEarned
    Int coinsEarned
    Timestamp finishedAt "phone time"
    Int utcOffsetMinutes "phone time zone"
    Timestamp receivedAt "trusted server time"
    Date streakDay "null: clock check failed"
  }
```

- **The track's node states come from one pointer:** lessons before `Child.currentLessonId`
  are done (replayable), it is the active node, the ones after are locked. The track's order
  is grade number → chapter number → lesson position.
- **What a lesson contains** (its activities and questions) is Epic 8 — not designed yet.

---

## 4. Placement test

Adding a child (Epic 5): the parent's yes/no baseline, the pledge, then the adaptive test.
Its results become the child's first `ChildSkill` rows.

```mermaid
---
config:
  theme: default
  themeCSS: "background-color: #ffffff !important; border-radius: 8px;"
---
erDiagram
  Child ||--o{ PlacementTest : "takes"
  PlacementTest ||--o{ BaselineAnswer : "starts from"
  BaselineQuestion ||..o{ BaselineAnswer : "is answered in"
  Subject ||..o{ BaselineQuestion : "checks"
  PlacementTest ||--o{ PlacementAnswer : "records"
  Question ||..o{ PlacementAnswer : "is asked in"
  Subject ||..o{ Question : "tests"
  Child ||--o{ ChildSkill : "starts at"

  PlacementTest {
    UUID id PK
    UUID childId FK "one test today"
    Timestamp pledgedAt "the 3-second pledge"
    Boolean bypassed "all skills at the basics"
    Timestamp startedAt
    Timestamp finishedAt
  }
  BaselineQuestion {
    UUID id PK
    String subjectCode FK "the skill it checks"
    Int position
    String textKey "e.g. Can they read words?"
  }
  BaselineAnswer {
    UUID testId PK, FK
    UUID questionId PK, FK
    Boolean isYes
  }
  Question {
    UUID id PK "draft - Epics 8 and 18"
    String subjectCode FK
    Int difficulty
    Boolean usesColor "skipped for visual needs"
    Any content "shape decided in Epic 8"
  }
  PlacementAnswer {
    UUID id PK
    UUID testId FK
    UUID questionId FK
    Int difficulty "level it was asked at"
    AnswerOutcome outcome "Magic Skip = skipped"
    Timestamp answeredAt
  }
```

---

## 5. Streak and the week

The Daily Streak with its freezes and Earn-Back (Epic 12), and the week every weekly thing
shares: the league week, Saturday to Friday (Epics 10, 12, 13).

```mermaid
---
config:
  theme: default
  themeCSS: "background-color: #ffffff !important; border-radius: 8px;"
---
erDiagram
  Child ||--|| ChildStreak : "keeps"
  Child ||--o{ StreakDay : "lights"
  Child ||--o{ ChildWeek : "is reported in"
  Week ||..o{ ChildWeek : "covers"
  Subject |o..o{ ChildWeek : "grew most"

  ChildStreak {
    UUID childId PK, FK
    Int days "0 when broken"
    Date lastLitOn
    Int freezes "0-4"
    Date nextFreezeOn "free recharge - null at 4"
    Int brokenDays "kept for Earn-Back"
    Date brokenOn "opens the 3-day window"
    Int earnBackLessons "0-2 done"
    Date earnBackUsedOn "how-often rule"
    Timestamp updatedAt
  }
  StreakDay {
    UUID childId PK, FK
    Date day PK "the child's calendar day"
    StreakDayKind kind "lit or frozen"
    Timestamp createdAt
  }
  Week {
    UUID id PK
    Date startsOn UK "a Saturday"
    Date endsOn "the Friday"
    Timestamp closedAt "results computed"
  }
  ChildWeek {
    UUID childId PK, FK
    UUID weekId PK, FK
    Int daysPlayed "3 or more earns a gift"
    Int frozenDays
    Int lessons
    Int questions "Rank's highlight stat"
    Int coinsEarned
    Int[] screenMinutes "a bar per day, Sat-Fri"
    String topSkillCode FK
    Timestamp closedAt
  }
```

- **A day with no row is "empty"** on the Streak screen; `StreakDay` holds only lit and
  frozen days.
- **`ChildWeek` is the weekly report**, written once when the week closes, so past weeks stay
  to compare after the per-action rows are pruned. The running week is counted live. Weekly
  EXP and the league result come from `LeagueMembership`.

---

## 6. Rank (Zakio Leagues)

Weekly groups of up to 30 children of the same animal league (Epic 10).

```mermaid
---
config:
  theme: default
  themeCSS: "background-color: #ffffff !important; border-radius: 8px;"
---
erDiagram
  Week ||..o{ LeagueGroup : "groups"
  LeagueTier ||..o{ LeagueGroup : "ranks"
  LeagueGroup ||--|{ LeagueMembership : "has up to 30"
  Child ||--o{ LeagueMembership : "joins"
  Week ||..o{ LeagueMembership : "counts"
  Child }o..|| LeagueTier : "plays in"

  LeagueTier {
    String code PK "chicks ... dragons"
    Int position UK "1-10"
    Int promotionSlots
    Int demotionSlots "0 for the first three"
  }
  LeagueGroup {
    UUID id PK
    UUID weekId FK
    String tierCode FK
    Timestamp createdAt
  }
  LeagueMembership {
    UUID childId PK, FK
    UUID weekId PK, FK "one group a week"
    UUID groupId FK
    Int weeklyExp "orders the board - others see"
    Int finalPosition "1-30 at week end"
    LeagueResult result "promoted, safe, demoted"
    Timestamp joinedAt "what places a child - to confirm"
    Timestamp resultSeenAt "the Saturday reveal"
  }
```

- A child who never opened Zakio that week has **no membership row**, so their league stays
  as it was (Epic 10's effort rules).

---

## 7. Shop, items and the room

One catalog for everything the child can own: room and garden items, clothes, the garden
itself and the Streak Freeze (Epics 13, 14).

```mermaid
---
config:
  theme: default
  themeCSS: "background-color: #ffffff !important; border-radius: 8px;"
---
erDiagram
  Collection ||--o{ Offer : "discounts"
  Collection |o..o{ Item : "groups"
  Child ||--o{ ChildItem : "owns"
  Item ||..o{ ChildItem : "is owned as"
  ChildItem ||--o| PlacedItem : "is placed as"
  Child ||--o{ PlacedItem : "arranges"
  Child ||--o{ Purchase : "makes"
  Item ||..o{ Purchase : "is bought in"
  Offer |o..o{ Purchase : "lowers"
  Child ||--o{ RoomHeart : "receives"
  Child ||--o{ RoomHeart : "gives"

  Collection {
    UUID id PK
    String code UK "space, jungle, ramadan ..."
    CollectionKind kind "standard or seasonal"
    Timestamp startsAt "on sale from"
    Timestamp endsAt "season end - null: always"
    String bannerPath "Storage path"
  }
  Offer {
    UUID id PK
    UUID collectionId FK
    Int percentOff
    Timestamp startsAt
    Timestamp endsAt
  }
  Item {
    UUID id PK
    String code UK
    ItemKind kind "room, garden, clothes, tool"
    ItemSlot slot "bed, frame, top, freeze ..."
    UUID collectionId FK "null: standalone"
    Int price "Zak Coins - 0: free"
    Int unlockLevel "player level - null: none"
    EarnedBy earnedBy "null: sold in the Shop"
    Boolean girlsOnly "earrings"
    String imagePath "downloaded once"
    Timestamp releasedAt "New tag"
  }
  ChildItem {
    UUID childId PK, FK
    UUID itemId PK, FK "owned once, forever"
    ItemSource source
    Int framePicture "frames: built-in 1-6"
    String photoPath "frames: real photo - family only"
    Timestamp acquiredAt
  }
  PlacedItem {
    UUID childId PK, FK "others see"
    Spot spot PK "bed, frame_1, top ..."
    UUID itemId FK "an owned item"
    Timestamp placedAt
  }
  Purchase {
    UUID id PK "made on the phone"
    UUID childId FK
    UUID itemId FK
    UUID offerId FK "null: full price"
    Int price "coins paid"
    Timestamp madeAt "phone time"
    Timestamp syncedAt "server time"
    PurchaseStatus status "accepted or rejected"
    String rejectReason
  }
  RoomHeart {
    UUID roomChildId PK, FK "the room's owner"
    UUID visitorChildId PK, FK "never shown"
    Date day PK "one heart a day"
    Timestamp createdAt
  }
```

- **Storage** is every `ChildItem` with no `PlacedItem`. Clothes being worn are
  `PlacedItem`s too (spots `top`, `bottom`, `shoes`, `hat`, `hair_accessory`, `earrings`),
  so "one item per spot" holds for the room, the garden and the avatar alike.
- **The garden is unlocked by owning it:** an `Item` of kind `garden_access` (level 5, a high
  price).
- **Streak Freezes are not owned items:** buying one adds to `ChildStreak.freezes`.
- **A real photo** is a file in the family's private Cloud Storage; the database keeps its
  path on the owned frame, so a frame in storage keeps its photo.

---

## 8. Coins, rewards and achievements

The coin record the server trusts (Epic 14), Mystery Boxes from every source (Epics 7, 10,
11, 12), the parent's gift (Epic 13) and the trophies on the shelf (Epic 13).

```mermaid
---
config:
  theme: default
  themeCSS: "background-color: #ffffff !important; border-radius: 8px;"
---
erDiagram
  Child ||--o{ CoinTransaction : "earns and spends"
  LessonAttempt |o..o| CoinTransaction : "pays"
  Purchase |o..o| CoinTransaction : "charges"
  RewardBox |o..o| CoinTransaction : "pays"
  Child ||--o{ RewardBox : "wins"
  Item |o..o{ RewardBox : "is won in"
  Week |o..o{ RewardBox : "league result"
  Chapter |o..o{ RewardBox : "chapter done"
  Child ||--o{ ParentGift : "receives"
  Parent ||..o{ ParentGift : "sends"
  Week ||..o{ ParentGift : "earns"
  Item ||..o{ ParentGift : "is given in"
  Child ||--o{ Trophy : "earns"
  Chapter |o..o{ Trophy : "badge"
  LeagueTier |o..o{ Trophy : "league trophy"

  CoinTransaction {
    UUID id PK
    UUID childId FK
    Int amount "+ earned, - spent"
    CoinReason reason
    UUID lessonAttemptId FK
    UUID purchaseId FK
    UUID rewardBoxId FK
    Timestamp createdAt
  }
  RewardBox {
    UUID id PK
    UUID childId FK
    BoxSource source "one box per event"
    Int tier "1-3 - names to confirm"
    UUID weekId FK "league result"
    UUID chapterId FK "chapter done"
    Int streakDays "milestone reached"
    Int welcomeDay "Welcome Week day 1-7"
    Int rewardCoins
    UUID rewardItemId FK
    Timestamp createdAt
    Timestamp openedAt
  }
  ParentGift {
    UUID childId PK, FK
    UUID weekId PK, FK "one gift per earned week"
    String parentId FK "who sent it"
    UUID itemId FK
    GiftMessage message
    GiftSignature signedAs
    Timestamp sentAt
    Timestamp openedAt
  }
  Trophy {
    UUID id PK
    UUID childId FK "others see"
    TrophyKind kind "chapter, league, streak"
    UUID chapterId FK
    String leagueTierCode FK
    Int streakDays
    Timestamp earnedAt
  }
```

- **`CoinTransaction` is the truth;** `Child.coinBalance` is its sum, kept in the same write.
  Coins enter only from a recorded lesson, level-up, box or the first-visit welcome gift, and
  leave only through an accepted `Purchase` — a rejected one charges nothing (the phone
  simply gives its coins back).
- **One box per event:** a source gives at most one box (one per league week, chapter,
  milestone and Welcome Week day), so a retry never doubles it.

---

## Rules every table follows

- **Keys** follow `schema/schema.gql`: the parent by their Firebase Auth uid, everything else
  by a `UUID`. Two additions: a **1:1 table** (`Avatar`, `ChildStreak`, `SurveyResponse`) is
  keyed by its owner's key; a **one-row-per-pair table** (`ChildSkill`, `StreakDay`,
  `ChildWeek`, `LeagueMembership`, `ChildItem`, `PlacedItem`, `RoomHeart`, `ParentGift`,
  `BaselineAnswer`) is keyed by the pair, so a repeat write cannot make a second row. Fixed
  lists (`Subject`, `LeagueTier`) are keyed by a readable `code`.
- **Rows made offline** (`LessonAttempt`, `Purchase`, `PlaySession`) get their `UUID` on the
  phone, so syncing twice never records twice.
- **Ownership:** every child row reaches its parent through `Child.parentId`. Deleting a
  child deletes all its rows (solid lines) and its photos; deleting the account deletes its
  children.
- **Server-owned (the app reads, only Cloud Functions write):** coins (`CoinTransaction`,
  `Child.coinBalance`), EXP and level, `ChildStreak`, `StreakDay`, `ChildWeek`,
  `LeagueMembership`, `RewardBox`, `Trophy`, `Purchase.status`, the catalog and the
  curriculum. The phone sends what happened (a finished lesson, a purchase); the server
  decides what it is worth — the anti-cheat rule of Epic 14.
- **What other families may see** (the leaderboard and room visits): a child's first name,
  avatar, level, the items placed in their room and garden (a frame with its built-in
  picture, never a real photo), trophies, weekly EXP and position. Never the parent, the child's age, needs, skills, coins or anything else; who gave
  a heart is never shown, even to the owner.
- **Cost:** one screen is one query — Data Connect returns related rows together (the Parent
  Dashboard reads each child with its avatar, streak, skills and league row in one
  operation), and no table needs a live listener.

## Lifetime of growing tables (proposed — to confirm)

| Table | Grows by | Kept |
|-------|----------|------|
| `LessonAttempt` | every finished lesson | 1 year (Epic 18 may need more for its model) |
| `StreakDay` | a child's day | 1 year |
| `PlaySession` | every Child Mode session | 8 weeks — screen time lives on in `ChildWeek` |
| `ChildWeek` | a child's week | the number of past reports to keep is open (Epic 12) — proposed 1 year |
| `LeagueGroup`, `LeagueMembership` | every week | 12 weeks — results live on in `Trophy` and `ChildWeek` |
| `RoomHeart` | every heart | 2 days — only needed for one-heart-a-day; the total is `Child.hearts` |
| `RewardBox` | every box | opened boxes 1 year |
| `ParentGift` | a gift a week | 1 year — the item lives on in `ChildItem` |
| `Trophy` | every achievement | kept: it is the trophy shelf |
| `CoinTransaction` | every coin event | kept: the coin record; after 2 years folded into one opening row per child |
| `Purchase` | every purchase | 2 years — what the child owns lives on in `ChildItem` |
| `Device` | every phone | removed after 180 days unseen |

## Not in the database

| Where | What |
|-------|------|
| Firebase Auth | The parent's phone number, Google / Apple identity and session |
| Cloud Storage | Real photos in frames; collection pictures and banners |
| Remote Config | App-wide numbers: the freeze cap and recharge days, Earn-Back window, milestone list, notification hours and caps, Welcome Week length, level curve, photo size |
| The phone | Child Mode's lock and resume state, scheduled local notifications, show-once flags (Shop tour, a collection's announcement, the milestone share banner), the catalog cache |
| Not stored | Share cards (drawn when shared); strongest and weakest skill (read from `ChildSkill`); item states in the Shop (computed) |

## What each epic needs, and where it lives

| Epic | Must be kept | Tables |
|------|-------------|--------|
| 2 Authentication | The parent's profile after sign-in | `Parent` (identity in Firebase Auth) |
| 3 Welcome Survey | The three answers, linked to the parent | `SurveyResponse` |
| 4 Parent Dashboard | Plan, each child's level, EXP, streak, freezes, coins, league, radar | `Subscription`, `Child`, `Avatar`, `ChildStreak`, `LeagueMembership`, `ChildSkill` |
| 5 Add New Child | Details, avatar, needs, baseline, pledge, answers, results | `Child`, `Avatar`, `PlacementTest`, `BaselineAnswer`, `PlacementAnswer`, `ChildSkill` |
| 6 Mode Transition | Session time limit, screen time, the PIN | `PlaySession`, `Parent.pinHash` |
| 7 Lessons Track | Grades, chapters, lessons, the active node, chapter badges | `Grade`, `Chapter`, `Lesson`, `Child.currentLessonId`, `Trophy` |
| 9 End Lesson | EXP, level-up bonus, new vs replay coins, the streak +1 | `LessonAttempt`, `Child`, `CoinTransaction`, `StreakDay` |
| 10 Rank | Weekly groups of 30, weekly EXP, results, the box, room visits | `Week`, `LeagueTier`, `LeagueGroup`, `LeagueMembership`, `RewardBox` |
| 11 Mystery Box | Box tier, its reward, opened or not | `RewardBox`, `CoinTransaction`, `ChildItem` |
| 12 Loyalty | Streak, freezes, Earn-Back, fair clock, milestones, Welcome Week, reminder settings, weekly report | `ChildStreak`, `StreakDay`, `LessonAttempt`, `RewardBox`, `Trophy`, `Child`, `Device`, `ChildWeek` |
| 13 Child Profile | Avatar, owned and placed items, frames and photos, trophies, garden, hearts, parent gift | `Avatar`, `ChildItem`, `PlacedItem`, `Trophy`, `RoomHeart`, `ParentGift` |
| 14 Shop | Catalog, collections, seasons, offers, purchases checked by the server, the Smart Goal | `Item`, `Collection`, `Offer`, `Purchase`, `CoinTransaction`, `Child.goalItemId` |
| 8, 15, 16, 17, 18 | Not written yet | Drafts only: `Question` (8, 18), `Subscription` (16); friends and teachers not drawn |

## Enums

| Enum | Values |
|------|--------|
| `ParentGender` | male, female, prefer_not_to_say |
| `ChildGender` | boy, girl |
| `Platform` | android, ios |
| `PlanStatus` | trial, active, grace, expired, cancelled |
| `Store` | google_play, app_store |
| `HeardFrom` | social_media, store_search, friend_or_family, school_or_teacher, other |
| `ParentGoal` | brain, language, focus, fun |
| `DailyPlayTime` | min_10_15, min_15_30, over_30 |
| `SessionEnd` | parent_exit, time_up, closed |
| `AnswerOutcome` | correct, wrong, skipped |
| `StreakDayKind` | lit, frozen |
| `LeagueResult` | promoted, safe, demoted |
| `CollectionKind` | standard, seasonal |
| `ItemKind` | room, garden, clothes, tool, garden_access |
| `ItemSlot` | wall, floor, curtain, bed, nightstand, wardrobe, desk, desk_chair, bookshelf, rug, frame, small_item, ceiling, fence, vehicle, play, seating, tree, pet, garden_decoration, top, bottom, shoes, hat, hair_accessory, earrings, streak_freeze, garden |
| `Spot` | the room's 15 (wall … ceiling, with frame_1/2 and small_1/2), the garden's 10 with an item (fence, vehicle_1/2, play_1/2, seating, tree, pet, garden_decoration_1/2) and the avatar's 6 clothes slots |
| `EarnedBy` | streak_7, streak_30, streak_100, streak_365, welcome_week |
| `ItemSource` | starter, purchase, mystery_box, parent_gift, earned |
| `PurchaseStatus` | accepted, rejected |
| `CoinReason` | lesson, practice, level_up, mystery_box, welcome_gift, purchase |
| `BoxSource` | league_week, chapter, streak_milestone, welcome_week |
| `TrophyKind` | chapter, league, streak |
| `GiftMessage` | proud_of_you, keep_shining, you_are_a_star, we_love_you |
| `GiftSignature` | mom, dad, mom_and_dad |

## To confirm with the owner

1. **Catalog, prices, offers and seasons in the database, not Remote Config.** Epics 13 and 14
   put them in Remote Config, but the server must check each purchase against the price and
   offer *at that time*, and sell new collections without an app update — both work best from
   dated rows in one place. Remote Config keeps the app-wide numbers.
2. **Subjects:** 5 radar axes (Epic 4), 4 test categories (Epic 5) and 3 preview subjects
   (Epic 7) disagree — `Subject` holds whichever list is decided (with Epic 18).
3. **Box tiers:** Golden / Silver / Wooden (Epic 10) or Pouch / Backpack / Chest (Epic 11) —
   stored as tier 1–3 until named. Epic 11's "daily tasks" trigger is not drawn: Epic 12
   dropped daily tasks.
4. **Parent PIN:** no epic sets it up. Proposed: hashed on `Parent`, so it works on every
   phone.
5. **Religion** (Epic 2, optional) is sensitive personal data — keep it, or drop it?
6. **The bell's unread alerts** (Epic 4): proposed on the phone, like the reminders; a server
   table only if alerts must follow the parent to another phone.
7. **Teacher's Note** (Epic 4): proposed written on the fly from the child's data, not
   stored — unless it becomes AI-written (Epic 18).
8. **Where the track starts after the test:** the test finds a level per skill, but the track
   is one path — which lesson becomes `currentLessonId`? (Epics 5, 7, 18.)
9. **What places a child in the week's league group** (Epic 10) — it sets
   `LeagueMembership.joinedAt`.
10. **Lesson hearts** (lives — Epic 7's "5/5") are not drawn (likely removed; room hearts
    are `RoomHeart`); the free trial lives in `Subscription` once Epic 16 is written.
11. **Epic 2 says Supabase;** this design is Firebase Auth + SQL Connect.
12. **The lifetimes** in the table above.
13. **Keys:** pair tables keyed by the pair and fixed lists keyed by a readable `code` go
    beyond `schema.gql`'s "UUID for everything else" — update that rule when the first table
    is written?
14. **Age:** Epic 5 asks for the child's age; the design keeps `birthYear` (worked out from
    it) so the age stays right as the child grows — Epic 14 now shows parents of children
    under 5 what their child is saving for.
