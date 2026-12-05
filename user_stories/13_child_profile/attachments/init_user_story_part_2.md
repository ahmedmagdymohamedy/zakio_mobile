### Epic 13: Child Profile — Part 2 (Items, Garden, Visits, Sharing, Parent Gift & Room Life)

_Part 1 (the card "Child Profile") holds the description, the principles, the avatar and the room (Stories 1–10)._

#### Phase 3: Items & Buying

**11. User Story: The Item Catalog** **As a** child, **I want** plenty of choices for every spot, **so that** my room looks different from everyone else's.

- **Acceptance Criteria (AC):**
  - **Every spot** (room and garden) offers at least **3 standalone items** that belong to no collection, plus **1 item from each collection**.
  - **Collections** are themed sets across all spots: **2 at launch** (Space and Jungle), with a new one added every month or two (e.g., Ocean, Football). A collection is a style only — completing it gives no reward.
  - All items are for everyone; nothing is locked to boys or girls.
  - **Earned-only items** (never sold), placed in their spots like any item:
    - streak milestones (Epic 12): 7 days → a flame lamp (small item), 30 → a golden frame, 100 → a special bed, 365 → a golden rocket ceiling hanging;
    - Welcome Week day 7 (Epic 12) → a Zakio plush (small item).
  - **Mystery Box** (Epic 11) rewards can be room or garden items the child doesn't own yet; higher tiers give pricier ones.

**12. User Story: Prices & Locks** **As a** business, **I want** prices that match learning effort, **so that** the room keeps the child coming back to lessons.

- **Acceptance Criteria (AC):**
  - Every price is an amount of **Zak Coins**, set in Remote Config. Beside a price the app may show its effort ("≈ 2 lessons"), from the coins a lesson pays (Epic 9).
  - A guide for setting prices:
    - a basic standalone item ≈ **2 lessons**; a nicer standalone item ≈ **5 lessons**;
    - a collection item ≈ **a week of lessons**;
    - big pieces (a deluxe bed or wardrobe, a car) ≈ **a month of lessons**;
    - the garden itself is **expensive** (Story 14).
  - The cheapest bed equals the first-visit welcome gift (Story 7).
  - **Level locks:** some items open at a player level (Epic 9) — a lock with the level number, then buyable. Locked items show what's coming, which gives a goal.
  - Not affordable yet: "N more lessons", counted from the coins still needed.

**13. User Story: Buying, Online & Offline** **As a** child, **I want** my purchases to work at once, even without internet, **so that** nothing stops my fun.

- **Acceptance Criteria (AC):**
  - Room and garden items are bought in the room's spot picker (Story 6) or in the Shop tab (Epic 14), where a new item is placed in its spot at once (Epic 14).
  - **Offline-first:** a purchase or placement is saved on the phone at once and synced as soon as the phone is online, so visitors see the update quickly.
  - The server checks every purchase when it syncs (Epic 14, Purchase Security). A purchase it rejects (only possible by tampering) is undone quietly: the item leaves and the coins come back.

#### Phase 4: The Garden

**14. User Story: Unlocking the Garden** **As a** child, **I want** to grow my home outside, **so that** I have a big goal to work toward.

- **Acceptance Criteria (AC):**
  - Before unlocking, the room shows a small garden sign (a tree with an arrow), with a lock and the level number. The first tap makes Zakio explain: reach the level, then buy the garden.
  - It opens at **player level 5** and is then bought with Zak Coins at a **high price** — a long-term goal (about six weeks of lessons).
  - Once bought, the sign switches between the **room view** and the **house view** (the room with the garden around it). The day and night sky follows the phone's time.

**15. User Story: The Garden's Spots** **As a** child, **I want** clear places outside for my bikes, games and friends, **so that** my garden grows with me.

- **Acceptance Criteria (AC):**
  - **11 spots**, used exactly like the room's (glow, picker, preview, buy, swap, storage):
    - **ground:** the grass (free) and the fence;
    - **2 vehicle spots:** bicycle → scooter → go-kart → motorbike → car, each opening at a higher level (Remote Config);
    - **2 play spots:** swing, slide, seesaw, trampoline, sandbox;
    - **1 group seating spot:** bench, picnic table with umbrella, tent;
    - **1 tree spot:** orange tree, apple tree, palm tree;
    - **1 pet spot:** a doghouse with a puppy, a cat basket, a rabbit hutch, a birdcage;
    - **2 small decoration spots:** fountain, lamp post, flower bed, mailbox.

#### Phase 5: Profile, Visits & Sharing

**16. User Story: My Card** **As a** child, **I want** my name and my achievements at a glance, **so that** I feel proud.

- **Acceptance Criteria (AC):**
  - A small card above the room: the avatar's face, the child's first name, level and Zak Coins. Beside it, the Friends button (Epic 15).
  - Tapping it opens **My Card**: the streak (days), the current league, the number of trophies and hearts — pictures and numbers only.

**17. User Story: Visiting a Room** **As a** child, **I want** to visit other children's rooms and leave a heart, **so that** we enjoy each other's rooms safely.

- **Acceptance Criteria (AC):**
  - Opened from a player's row in the Rank leaderboard (Epic 10) or from Friends (Epic 15).
  - **Two avatars:** the visitor's avatar comes into the room; both stand in the middle, turned a little toward each other, and wave hi.
  - **Read-only:** no picker, storage, Shop or editing. Only the first name, avatar, level, room and garden show.
  - **Tapping an item** shows its picture and where it comes from: the Shop (a coin icon) or how it is earned. It counts as interest for the visitor's next goal (Epic 14, Story 13).
  - **Real photos are hidden:** frames show their built-in picture.
  - **Heart:** a visitor can tap a big heart, once per day per room.
  - **Hearts are a number only:** the owner sees how many hearts their room got (and "3 new hearts!" since their last visit), never who gave them.
  - The visited room is the owner's latest synced version.

**18. User Story: Sharing the Room** **As a** parent, **I want** to share my child's room as a picture, **so that** family and friends see what they built.

- **Acceptance Criteria (AC):**
  - **The picture:** the room (or the whole house, once the garden is bought), the avatar, the child's first name, and a small, tasteful Zakio logo — no QR code or link.
  - **Real photos:** a clear switch on the share screen, "Show [Child's Name]'s real photos", **off** by default, with one line saying what it shows.
  - **From the child zone:** a share button with a padlock opens the Parent Gate (until the child reaches the age for sharing alone, Epic 6, Age Rules); the app releases its lock, shares, returns to the room and locks the device again (Epic 6; as in Epic 12, Story 7).
  - **From the parent zone:** on the Parent Dashboard (Epic 4) the parent opens "[Child's Name]'s Room" — view-only, real photos shown — and shares it from there.

#### Phase 6: The Parent Gift (shortly after launch)

**19. User Story: A Gift From Mom & Dad** **As a** parent, **I want** to send my child a gift in their room, **so that** I can reward their effort and they feel my pride.

- **Acceptance Criteria (AC):**
  - **Earned by the child's effort:** every league week (Saturday to Friday) in which the child played **3 days or more** gives the parent **one gift** to send to that child. It can be sent until the end of the next week; gifts don't pile up.
  - **Where:** a "Send a gift to [Child's Name]" button in the child's "This Week" report (Epic 12, Story 15) and a small gift badge on the child's card in the Parent Dashboard (Epic 4).
  - **Choosing:** 3 items the child doesn't own yet, picked by the game — the child's current goal item first (Epic 14, Story 14) — and one of 4 voiced messages ("Proud of you!", "Keep shining!", "You're a star!", "We love you!"), signed "Mom", "Dad" or "Mom & Dad".
  - **Receiving:** a wrapped box appears in the room. Next visit, Zakio says "You have a gift from your parents!"; tapping the box opens it like a Mystery Box (Epic 11), the message plays, and the item goes to its spot if empty, otherwise to storage.
  - **Free:** a grant from the game — no real money and none of the child's coins.

#### Phase 7: Room Life & Moments

**20. User Story: Zakio Drops By** **As a** child, **I want** Zakio to notice what's new in my room, **so that** I feel people are looking at my room.

- **Acceptance Criteria (AC):**
  - When the child opens My Room and something is new since their last visit, Zakio walks in, reacts, and walks out:
    - a new item (bought, a gift or from a Mystery Box): he points at it — "I love your new bed!";
    - a new trophy: he claps while the trophy glows softly on the shelf;
    - new hearts from visitors: "3 friends visited your room and left hearts!"
  - At most one visit per opening, with the two newest things at most; nothing new, no visit. Never during the first-visit guide (Story 7).

**21. User Story: Birthday in the Room** **As a** child, **I want** my room to celebrate my birthday, **so that** I feel Zakio loves me.

- **Acceptance Criteria (AC):**
  - On the child's birthday (from their date of birth, Epic 5; 29 February counts on 28 February in other years), in the family's time zone.
  - **The room** wears balloons, a garland and a cake all day — decorations that take no spot — on the birthday and, if the child doesn't come that day, on their first visit within the next 7 days.
  - **Zakio** comes in with the cake and sings a short birthday song; the avatar waves.
  - **Zakio's gift:** a wrapped box labelled "From Zakio — Happy Birthday!", opened like a Mystery Box (Epic 11). Inside, a special birthday item (earned only; a different one each year, e.g., a party hat, a balloon ceiling hanging). It goes to its spot if empty, otherwise to storage. An unopened box waits in the room.
  - **The parent:** a push notification at 9:00 that morning from the server — even if the app hasn't been opened for a long time: "Happy birthday, Ahmed! Zakio has a special gift waiting in his room." If the account has an email, a birthday email with the same greeting and gift, with an unsubscribe link.
  - **Parent Dashboard:** that day, "Today is Ahmed's birthday — send him a gift!": one extra parent gift that needs no played days (Story 19, once the parent gift is live).
  - **Privacy:** visitors never see the birthday decorations or the date.

**22. User Story: The Room Album** **As a** child, **I want** an album of how my room looked over time, **so that** I see how much I've built.

- **Acceptance Criteria (AC):**
  - **Taken automatically:** the empty room on the first visit, then after every 5 changes (placing, swapping, removing), when the garden is bought, and once a month if the room changed.
  - Kept on our side with the child's account, each with its date; at most 60 — the first (empty) one always stays, then the oldest go first.
  - **The album** — free, never in a spot — lies on the desk once there are two pictures (on the bookshelf without a desk; beside the rug without either). Tapping it opens big pages, each a picture of the room with its date; swiping turns the page.
  - **Private:** visitors don't see the album.
  - **Parents:** in the room view from the Parent Dashboard, the album too, plus "Then & Now": the first picture beside today's room, as one picture to share (Story 18's rules).
  - _Dev Note:_ a snapshot is saved as the room's list of items and spots and drawn again when opened — no image files, almost no storage.

**23. User Story: Calm Room Sounds** **As a** child, **I want** my room to sound alive, **so that** it feels like a real place.

- **Acceptance Criteria (AC):**
  - In My Room only: very quiet, light background sounds — birds by day, soft crickets at night, following the window.
  - They fade in and out, follow the music key's mute and the phone's silent switch, and never cover Zakio's voice (owner, 2026-12-05).

#### Values the Team Can Change Without an Update (Remote Config)

- The welcome gift, every price, and the level of every level-locked item.
- The garden: its level (5) and its price.
- The trophies shown on the shelf (6), the hearts per visitor per day (1), and the photo size.
- The parent gift: the days needed (3) and the time it can be sent.
- The birthday push time (9:00) and the album's rhythm and size (every 5 changes, 60 pictures).

#### Dependencies

- **Epic 4 (Parent Dashboard):** viewing and sharing the child's room; the gift badge.
- **Epic 2 (Authentication):** the parent's email, for the birthday email.
- **Epic 5 (Add New Child):** the parent's quick avatar step and the child's date of birth.
- **Epic 6 (Mode Transition):** the My Room tab; the first Child Mode start opens My Room once; the Parent Gate and re-locking.
- **Epic 7 (Lessons Track):** chapter badges for the shelf; "Let's take a lesson" opens the track.
- **Epic 9 (End Lesson):** the coins a lesson pays (the price unit) and the player level.
- **Epic 10 (Rank):** league trophies; visiting from the leaderboard.
- **Epic 11 (Mystery Box):** room items as rewards; the gift's opening.
- **Epic 12 (Loyalty):** milestone trophies and items; the Welcome Week item; the weekly report's gift button; the notification rules (the birthday push is the second server push).
- **Epic 14 (Shop):** sells room items, garden items and clothes.
- **Epic 15 (Friends):** visiting friends' rooms; the Friends button beside My Card.

#### Not in This Epic

- Drag-and-drop placement, at any age.
- Selling items or returning them to the Shop.
- Animations per item, and motions for sale.
- Rewards for completing a collection.
- Showing who gave a heart, or a child's real photo to other children.
- Licensed characters, brands or real logos.
- How the avatar and items are drawn (decided at implementation).
- **Planned for later, not in this version:** the avatar uses the room's items — waters the plant, sleeps on the bed, sits at the desk, and so on.
