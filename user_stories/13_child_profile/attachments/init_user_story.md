### Epic 13: Child Profile — My Room (Avatar, Room, Garden & Visits)

**Description:** "My Room" is the child's own place in Zakio and their profile: a cartoon avatar that looks like them, standing in a room that starts empty and that they furnish, spot by spot, with the Zak Coins they earn by learning — later with a garden outside. It plays on the child's imagination and their feeling of growing themselves and their home. Other children can visit the room, and parents can share it and, shortly after launch, send gifts into it. It is the **Profile** tab of the child's navigation (Epic 6).

**Roles:** the **child** builds their look and decorates; the **parent** sets the starting look, adds real photos, views, shares and sends gifts; **visitors** (other children) only look and leave a heart; **Zakio** is the guide.

_Part 2 (the card "Child Profile — Part 2") holds the items and buying, the garden, the profile card, visits, sharing, the parent gift, room life and moments (Zakio's visits, birthdays, the album, sounds), tunable values and dependencies._

#### Principles (apply to every story)

- **Zakio guides, the avatar is the child:** Zakio (the mascot) speaks, explains and points, as everywhere in the app. The avatar represents the child: it never explains anything — it only waves hi and shows joy.
- **Fixed spots, never drag-and-drop:** every item has its own spot in the room or the garden, at every age. The child only taps.
- **Pictures, not words:** prices, locks and progress are icons and numbers; everything Zakio says is voiced (Arabic in Modern Standard Arabic).
- **Calm and alive:** a day-and-night window and gentle motion keep the room alive; items themselves are still pictures (no per-item animation).
- **Nothing is ever lost:** an owned item stays forever. No selling, no returning to the Shop; swapping between owned items is free.
- **Kind economy:** an item the child can't afford yet shows how many lessons are left ("3 more lessons"), never "not enough coins".
- **Original art only:** no licensed characters, brands or real logos — every item is Zakio's own design.

#### Phase 1: The Avatar

**1. User Story: The Avatar's Look** **As a** child, **I want** a cartoon character that looks like me, **so that** the room feels like mine.

- **Acceptance Criteria (AC):**
  - An ordinary human child — never an alien or a creature — in a cartoon take on Zakio's design style: big head, small body, arms, hands and legs.
  - **Boy or girl**, following the child's Gender (Epic 5); the parent can change it in the child's settings.
  - **Features (free, changeable any time):** skin tone (6), hair style (8 for boys, 8 for girls), hair colour (8), eye shape (5), eye colour (6), eyebrows (4), smile (4), cheeks or freckles (on/off), glasses (4 shapes or none).
  - **Never offered:** a mustache or beard, make-up, tattoos, a hijab, or grown-up clothes. Earrings are allowed for girls.

**2. User Story: Starting Look & First Customization** **As a** parent of a young child, **I want** to set my child's starting look quickly, **so that** the avatar already looks like them when they first meet it.

- **Acceptance Criteria (AC):**
  - **Parent (Epic 5, adding the child):** a quick avatar step — boy or girl from the Gender field, then skin tone, hair style and hair colour, with a ready look pre-selected so it takes seconds.
  - **Child (first visit to My Room, Story 7):** the full customization screen opens once, filled with the parent's look. Every choice is a big picture; a large "Done" check closes it at any time.
  - **Later:** an edit button in My Room reopens the customization at any time.

**3. User Story: Avatar Clothes** **As a** child, **I want** to dress my avatar, **so that** I can show my style.

- **Acceptance Criteria (AC):**
  - Every avatar starts with **3 free outfits**.
  - More are bought in the Shop (Epic 14): tops (t-shirts, hoodies), bottoms (trousers, shorts, skirts), shoes, caps and hats, hair clips and bows, and earrings for girls.
  - Owned clothes are swapped for free in the customization screen. Clothes are for everyone; nothing is locked to boys or girls.

**4. User Story: Avatar Motion** **As a** child, **I want** my avatar to feel alive, **so that** I love visiting my room.

- **Acceptance Criteria (AC):**
  - **Idle:** one calm idle (breathing, blinking), the same for everyone.
  - **Hi:** the avatar waves hi to whoever enters the room — the child, a visitor, or the parent viewing it. A visiting child's avatar stands facing it and waves back (Story 17).
  - **Joy:** a short happy jump when an item lands in the room.
  - **Clothes follow the body:** when an arm moves, the sleeve moves with it; nothing floats or clips.
  - Motions are never sold.

#### Phase 2: The Room

**5. User Story: The Room's Spots** **As a** child, **I want** clear places for each kind of furniture, **so that** I always know where things go.

- **Acceptance Criteria (AC):**
  - **15 spots**, each holding one item (frames and small items have two spots each):
    - **The room itself:** the wall (paint or wallpaper), the floor (wood, tiles or carpet), and the curtain of the window (the window itself is fixed and free).
    - **Furniture:** the bed, the nightstand, the wardrobe, the desk, the desk chair, the bookshelf (it holds the trophies, Story 9), and the rug under the avatar's feet.
    - **Decoration:** 2 wall frames, 2 small-item spots (a plant, a cute basket, a lamp, a ball, a globe), and the ceiling hanging (planets, stars, a lamp).
  - The room starts **empty**: a plain free wall and floor, the window, and the avatar standing in the middle.
  - The desk chair's spot appears once a desk is placed; removing the desk moves the chair to storage too.

**6. User Story: Placing & Swapping Items** **As a** child, **I want** to tap a spot and choose what goes there, **so that** decorating is easy and fun.

- **Acceptance Criteria (AC):**
  - Every empty spot glows softly with a "+". Tapping a spot (empty or filled) opens that spot's picker:
    - **owned items first** (free to place), then items to buy (sorted by price), then items locked by level (a lock with the level number);
    - each shows its picture and its price (coin icon and number).
  - **Preview:** tapping an item shows it in its spot in the room, with a big "Buy" button showing the price and an "X" to go back.
  - **Buy:** coins fly from the wallet, the item lands with a soft bounce and a light sound, and the avatar jumps for joy (Story 4). Buying happens in one place, so a double tap can't buy twice.
  - **Swap:** choosing another owned item replaces the current one at once; the old one goes to storage. "Remove" empties the spot.
  - **Storage box:** an icon in the room opens every owned item that is not placed, grouped by spot, ready to place again.

**7. User Story: The First Visit (Guided by Zakio)** **As a** child entering my room for the first time, **I want** Zakio to show me what to do, **so that** I start decorating at once and want more.

- **Acceptance Criteria (AC):**
  - The first time Child Mode starts (Epic 6), the app takes the child to My Room — once per child.
  - **Step 1:** the customization screen (Story 2).
  - **Step 2:** the empty room appears and the avatar waves hi.
  - **Step 3:** Zakio, voiced: "Your room is empty! You need a bed to sleep in — let's buy one!" A **welcome gift** of Zak Coins flies into the wallet: exactly enough for the cheapest bed. Zakio points at the glowing bed spot.
  - **Step 4:** the child taps it, previews and buys a bed (Story 6); the avatar jumps for joy.
  - **Step 5:** Zakio: "Great! Let's get something else… oh, we don't have enough coins. Let's take a lesson to earn more!" A big button opens the Home track (Epic 7) at the next lesson.
  - If the app closes mid-way, the next visit continues from the step reached.

**8. User Story: Frames & Real Photos** **As a** child, **I want** to put a picture I love in my frames — even a real photo of me — **so that** my room is truly mine.

- **Acceptance Criteria (AC):**
  - Buying a frame buys its **frame design**. What's inside is chosen any time, for free: one of **6 built-in pictures** (Zakio's own art) or a **real photo**.
  - **Real photo:** choosing it opens the Parent Gate (Epic 6), until the child reaches the age for adding photos alone (Epic 6, Age Rules). The parent picks a photo from the gallery or the camera and crops it to a square; then the app returns to the room and locks the device again (as in Epic 12, Story 7).
  - **Privacy:** a real photo is seen only by this family, on its own devices. Visitors see the frame with its built-in picture instead (Story 17), and a shared picture hides it unless the parent switches it on (Story 18).
  - **Storage, kept tidy:**
    - the photo is made small before upload and kept in the family's private online storage, so it survives a new phone;
    - one photo per frame — replacing it deletes the old one, and a frame in storage keeps its photo;
    - deleting a child or the account deletes their photos; photos no frame uses are removed automatically.
  - Offline, the photo shows at once and uploads when the phone is back online.

**9. User Story: The Trophy Shelf** **As a** child, **I want** my achievements to stand in my room, **so that** everyone sees what I've learned.

- **Acceptance Criteria (AC):**
  - **Trophies** (never bought): a badge for every finished chapter (Epic 7), an animal-tier trophy for every league promotion (Epic 10), and a trophy for every streak milestone (Epic 12).
  - Trophies stand on the bookshelf. When the first trophy is earned and no shelf is placed, a simple shelf is given free and placed.
  - The shelf shows the **6 newest** trophies. Tapping it opens the **Trophy Cabinet**: every trophy as a picture, with an icon for where it came from.

**10. User Story: The Living Window** **As a** child, **I want** my room's window to follow the real time of day and the year's occasions, **so that** the room feels alive.

- **Acceptance Criteria (AC):**
  - By the phone's time: morning light, a bright afternoon, an orange sunset, and a night sky with moon and stars. Clouds drift slowly.
  - At night the room's light softens a little. The garden's sky follows the same time (Story 14).
  - **Occasions, all automatic:** a crescent and a lantern in the night sky during Ramadan; small fireworks and a festive garland on the nights of Eid al-Fitr and Eid al-Adha; now and then a light rain on winter days (December to February).
  - Nobody sets dates by hand: Ramadan and the Eids are worked out each year from the Hijri calendar, winter from the month. A day's difference from the moon sighting is fine for decoration.
