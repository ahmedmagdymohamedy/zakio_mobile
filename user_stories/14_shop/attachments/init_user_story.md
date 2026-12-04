### Epic 14: Shop (Spending Zak Coins)

**Description:** The Shop is where the child spends the Zak Coins they earn by learning: items for their room and garden, clothes for their avatar, and Streak Freezes. It is the **Shop** tab of the child's navigation (Epic 6). The app always sets the child's next goal, so the child never has to choose one. New collections, seasonal collections and offers keep it fresh. Real money never appears here.

#### Principles (apply to every story)

- **Coins only:** everything is bought with Zak Coins earned in the app. No real money, no buying coins, no trading or gifting coins between children. Subscriptions live only in the parent zone (Epic 16).
- **Very simple and calm:** few things on screen at once, big pictures, two big cards per row, numbers and icons instead of words, soft colours. Only two tags ever appear on an item: "New" and an offer tag. Nothing that tires the eye.
- **No hard choices:** the app sets the goal (Story 12); the child only taps.
- **Kind economy:** an item the child can't afford yet shows "N more lessons", never "not enough coins".
- **Fair:** nothing in the Shop gives EXP or helps in the league, and nothing random is sold (no boxes).
- **Nothing is lost:** no selling and no returning items (Epic 13).

#### Phase 1: The Shop Screen

**1. User Story: Opening the Shop** **As a** child, **I want** to reach the Shop easily, **so that** I can spend my coins whenever I like.

- **Acceptance Criteria (AC):**
  - Opened from the **Shop** tab, and by tapping the coin wallet anywhere in the child zone.
  - **First visit:** Zakio gives a short voiced tour once, pointing at the four sections and the goal card.
  - The catalog is kept on the phone, so the Shop opens at once, even offline.

**2. User Story: The Shop's Layout** **As a** child, **I want** a clear, uncluttered Shop, **so that** I find things without reading.

- **Acceptance Criteria (AC):**
  - **Top:** the coin wallet and the goal card (Story 12).
  - **Banner:** one illustrated banner for the current new or seasonal collection (Story 13), when there is one.
  - **Four sections** as big icons: **Room**, **Garden**, **Clothes** and **Tools**.
    - **Room:** a row of spot icons (bed, desk, wardrobe, …); tapping one shows that spot's items.
    - **Clothes:** the avatar stands at the top; a row of icons per kind (tops, bottoms, shoes, hats, hair accessories, earrings for girls).
    - **Garden:** before it is unlocked, only the garden itself, locked by level (Epic 13, Story 14); afterwards its spots, like the Room.
    - **Tools:** the Streak Freeze.
  - Items show as big cards, two per row: picture and price (coin icon and number).

**3. User Story: An Item's State** **As a** child, **I want** to understand each item at a glance, **so that** I know what I can do with it.

- **Acceptance Criteria (AC):**
  - **Owned:** a check mark; tapping it places or wears it.
  - **Buyable:** the price.
  - **Not yet:** the price and "N more lessons".
  - **Locked:** a lock with the level number.
  - **Earned only:** the icon of where it is earned (e.g., the flame for a 30-day streak); it can't be bought (Story 11).
  - **Tags:** "New" on a new collection's items, and the offer tag (Story 14).

#### Phase 2: Buying

**4. User Story: Preview & Buy** **As a** child, **I want** to see an item before I buy it, **so that** I buy what I really want.

- **Acceptance Criteria (AC):**
  - Tapping an item opens a big preview:
    - a room or garden item as a large picture;
    - clothes worn by the avatar;
    - the Streak Freeze with the four ice slots and how many the child holds.
  - The price in coins, with its effort beside it ("≈ 2 lessons").
  - A big **"Buy"** button and an "X" to go back. These two taps are the confirmation; one purchase runs at a time, so a double tap can't buy twice.

**5. User Story: The Purchase Animation** **As a** child, **I want** my purchase to feel magical, **so that** buying is a happy moment.

- **Acceptance Criteria (AC):**
  - The coins fly from the wallet into the item, while the wallet counts down.
  - Then the item flies into its tab: the **Profile** tab for room, garden and clothes items, the **Home** tab for a Streak Freeze. The tab bounces once.
  - A light sound and a haptic tick go with it.

**6. User Story: Where the Item Goes** **As a** child, **I want** my new item ready at once, **so that** I see it right away.

- **Acceptance Criteria (AC):**
  - **Room and garden items** are placed in their spot at once; the old item goes to storage (Epic 13). For kinds with two spots (frames, small items), an empty spot is used first, otherwise the first one.
  - **Clothes** are worn at once.
  - **Streak Freeze:** added to the child's freezes (Epic 12), never above 4; at 4 the item shows as full.

**7. User Story: Purchase Security** **As a** business, **I want** every purchase made on the phone to be checked by the server, **so that** tampering can't create items or coins.

- **Acceptance Criteria (AC):**
  - **Offline-first:** a purchase is saved on the phone at once and synced as soon as the phone is online (Epic 13). The wallet can never go below zero.
  - **On sync the server re-checks every purchase:**
    - the item exists and was on sale at that time;
    - the price matches the catalog, or a real offer at that time;
    - the child's level allowed it;
    - the item wasn't already owned (freezes: not above 4);
    - the child's record of earned coins covers it.
  - Coins themselves are only accepted from recorded lessons and rewards.
  - Anything illogical is **rejected and undone** quietly: the item leaves and the coins come back. Repeated rejections are flagged for the team.
  - _Dev Note:_ The server keeps the coin record (every coin earned and spent) and has the final word; the method is decided at implementation.

#### Phase 3: What's Sold

**8. User Story: Room & Garden Items** **As a** child, **I want** many items for every spot, **so that** my room is unique.

- **Acceptance Criteria (AC):**
  - The catalog of Epic 13 (Stories 11–12): for every spot at least 3 standalone items plus 1 from each collection.
  - The same items as the room's spot picker, at the same prices.

**9. User Story: Clothes** **As a** child, **I want** clothes for my avatar, **so that** I can change my style.

- **Acceptance Criteria (AC):**
  - Kinds: tops (t-shirts, hoodies), bottoms (trousers, shorts, skirts), shoes, caps and hats, hair clips and bows, and earrings for girls.
  - Each kind offers at least 3 standalone items plus 1 from each collection. Clothes are for everyone.

**10. User Story: Tools — the Streak Freeze** **As a** child, **I want** to buy a Streak Freeze, **so that** my streak is protected.

- **Acceptance Criteria (AC):**
  - The only tool: one **Streak Freeze**, about **60 Zak Coins** (Remote Config), up to the cap of 4 (Epic 12).
  - No EXP boosts, no boxes, no other power-ups.

**11. User Story: Earned-Only Items as Goals** **As a** child, **I want** to see the special items I can win, **so that** I have something to work toward.

- **Acceptance Criteria (AC):**
  - Earned-only items (Epic 13, Story 11: streak milestone items, the Welcome Week plush) appear in their section with the icon of where they are earned.
  - Tapping one shows the item and how to earn it, as a picture (e.g., the flame with "30"). No buy button.

#### Phase 4: Goal, Collections & Seasons

**12. User Story: The Smart Goal** **As a** child, **I want** a clear next thing to save for, set for me, **so that** I always know why I'm collecting coins.

- **Acceptance Criteria (AC):**
  - The app always keeps **one goal**; the child never picks.
  - **How the goal is picked:**
    - an item for an **empty room spot** first, in this order: bed, desk, wardrobe, rug, nightstand, desk chair, bookshelf, frame, small item, ceiling hanging, curtain, wall, floor;
    - then items from the **newest collection**; then **clothes**; then the **garden** once its level is reached, then garden items;
    - never owned, earned-only or level-locked;
    - its price is more than the child has now and reachable in about **3–7 days** of lessons at the child's recent pace; if nothing fits, the nearest above.
  - **Shown** as a small card on Home (Epic 7) and at the top of the Shop: the item's picture, a bar of coins toward its price, and "N more lessons".
  - **Reached:** when the coins cover it, the card glows and Zakio says "You can get it now!"; tapping it opens the item's preview (Story 4).
  - **Next:** when the goal is bought, or owned another way (a gift, a Mystery Box), a short celebration plays and the next goal is picked.
  - Spending coins on something else lowers the bar honestly.

**13. User Story: New Collections & the Banner** **As a** business, **I want** to launch new collections with a beautiful banner, **so that** children come back to see what's new.

- **Acceptance Criteria (AC):**
  - A new collection arrives every month or two **without an app update**; its pictures download once and stay on the phone.
  - **Banner:** one illustrated banner at the top of the Shop, designed per collection; it opens that collection. Its picture, collection, start and end dates come from Remote Config.
  - Zakio announces a new collection once, the next time the child opens the Shop.
  - The "New" tag stays on its items for 2 weeks (Remote Config).
  - Offline, before the pictures arrive, the banner is hidden and the new items wait.

**14. User Story: Seasonal Collections & Offers** **As a** business, **I want** seasonal collections and offers, **so that** the Shop follows the family's year.

- **Acceptance Criteria (AC):**
  - **Seasons:** Ramadan (lanterns, decorations), Eid al-Fitr, Eid al-Adha and summer collections appear only in their season (dates in Remote Config) with their banner. They come back every year; bought items stay forever.
  - **Offers** are tied to a season or to a new collection's launch: a discount and its dates, in Remote Config.
  - An item on offer shows its new price, the old price crossed out, and a small offer tag. Never a countdown, never "hurry".

#### Values the Team Can Change Without an Update (Remote Config)

Every price (the Streak Freeze ≈ 60 coins); offers and their dates; the banner; the seasons' dates; the "New" tag's length; and the Smart Goal's reach (3–7 days).

#### Dependencies

- **Epic 6:** the Shop tab, in the child's tabs: Home, Rank, Shop, Profile.
- **Epic 7:** the goal card on Home.
- **Epic 9:** the coins a lesson pays (for "N more lessons" and "≈ N lessons").
- **Epic 12:** the Streak Freeze and its cap.
- **Epic 13:** the room and garden catalog, clothes, placement, storage and earned-only items.
- **Epic 16:** anything with real money, in the parent zone.

#### Not in This Epic

- Real money, or buying coins.
- Daily deals, countdowns or pressure to buy.
- Boxes or anything random for sale; EXP boosts.
- Trading or gifting coins between children; selling or returning items.
- The child choosing their own goal.
