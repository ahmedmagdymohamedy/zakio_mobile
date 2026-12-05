### Epic 15: Friends (Parent-Made Friendships, Visits & Congratulations)

**Description:** Friends let a child share Zakio with the children they already know — a cousin, a classmate, a neighbour — safely. Parents make every friendship, family to family; children never search for, request or add anyone. A child sees their friends in the Profile tab, visits their rooms and leaves a heart, and congratulates them when they earn a trophy. Brothers and sisters are friends by themselves.

**Roles:** the **parent** invites and accepts friends, removes them and turns Friends on or off; the **child** visits friends and congratulates them; **Zakio** is the guide.

#### Principles (apply to every story)

- **Parents make friendships:** a friendship needs both families' parents (until the Age Rules say otherwise, Story 5). Children never search, send requests or add anyone, and nobody is added from the Rank leaderboard.
- **Nothing free-form between children (in this version):** no messages, typing, voice, photos, coins or items pass between children. They visit, leave a heart and congratulate.
- **Only good news:** friends see each other's good moments — a new trophy — never a broken streak, a demotion or a mistake.
- **Safe details only:** friends see only what Story 9 lists.
- **No competition, no rewards:** friends are never ranked against each other, and nothing is given for inviting, for a family joining, or for having friends.
- **Zakio guides, pictures before words:** in the child zone everything is faces, icons and numbers; what Zakio says is voiced (Arabic in Modern Standard Arabic).
- **Grows with the child:** what needs a parent today is done by the child alone once they reach the age set for it (Epic 6, Age Rules).

#### Phase 1: Making Friends (Parent Zone)

**1. User Story: Inviting a Friend** **As a** parent, **I want** to send another family an invite for my child, **so that** our children can be friends in Zakio.

- **Acceptance Criteria (AC):**
  - In the parent zone, the child's **Friends** section (Story 6) has **"Invite a friend"**.
  - Each tap makes a **new invite code** for one friendship: short, easy to read aloud and type (e.g., ZK-4F7Q), with no letters that look alike (O and 0, I and 1).
  - The phone's share sheet opens with a short message, the **invite link** and the code, ready for WhatsApp or any app. The screen also shows the code in large letters, with a Share button to send it again.
  - The code and the link reveal nothing about the child. Only a signed-in parent who opens them in Zakio sees the child's avatar and first name (Story 2).

**2. User Story: Accepting an Invite** **As a** parent who received an invite, **I want** to accept it for one of my children in a few taps, **so that** the friendship starts at once.

- **Acceptance Criteria (AC):**
  - **By link:** the link opens Zakio. If the phone is in Child Mode, the Parent Gate comes first (Epic 6) and the device locks again afterwards; if the parent is not signed in, the invite waits until they are.
  - **By code:** the child's Friends section has **"I have a code"**, where the parent types the code.
  - **The invite page:** the inviting child's avatar and first name, then "Who will be [Name]'s friend?" with this family's children as avatar faces; with one child, it is already chosen. A child whose Friends are off is not offered.
  - **"Accept"** makes the friendship: each child appears in the other's friends list at once. **"Not now"** closes the page; the code stays usable until it ends (Story 3).
  - **The inviting parent** gets one notification: "Mariam is Ahmed's friend now!", following the notification rules of Epic 12 (Story 8): inside quiet hours it waits for the morning, and it counts toward the daily cap.
  - **Kind messages when it can't be done:**
    - an ended or used code: "This invite has ended. Ask for a new one.";
    - the same family, or already friends: "They're already friends!";
    - either child at the friends limit (Story 6): "[Name] has the most friends allowed. Remove a friend to add a new one.";
    - no internet: "Connect to the internet to add a friend", with Try Again.
  - **No Zakio yet:** the link opens the app store. After installing, signing up and adding a child (Epic 5), the parent opens the link again or types the code, which the link's web page also shows.
  - _Dev Note:_ carrying the invite through the install by itself, where the phone allows it, is decided at implementation; typing the code always works.

**3. User Story: Invites Clean Up After Themselves** **As a** system, **I want** unused invites to end and disappear by themselves, **so that** no screen is needed to manage them and nothing piles up.

- **Acceptance Criteria (AC):**
  - Each code makes **one friendship**, then ends.
  - An unused code ends **48 hours** after it was made.
  - A child has at most **20 open codes**. Making one more silently ends the oldest.
  - The server deletes ended and used codes automatically, every day.
  - **No invite screens:** no list of sent invites, nothing to cancel; an unused invite simply ends. The friends list (Story 6) and the new-friend notification (Story 2) show when one was used.

**4. User Story: Brothers & Sisters** **As a** parent of several children, **I want** my children to be friends by themselves, **so that** they can visit each other's rooms with no invites.

- **Acceptance Criteria (AC):**
  - The children of one account are friends with each other automatically, from the moment a child is added (Epic 5).
  - They come first in the friends list, with a small house icon.
  - They don't count toward the friends limit and can't be removed. Turning a child's Friends off (Story 6) hides them too.
  - Deleting a child removes them from their brothers' and sisters' lists.

**5. User Story: Friends Grow Up Too** **As a** system, **I want** friendships to follow each child's own age, **so that** an older child acting alone never decides for a younger one.

- **Acceptance Criteria (AC):**
  - Every step of Stories 1–3 is done by the parent until the child reaches the age for **managing friends** (inviting, accepting, removing). That age is set only in the Age Rules list of Epic 6, never in this epic.
  - After that age, the same steps — invite, accept, remove — appear in the child's own Friends screen, with no Parent Gate.
  - **Each side follows its own age:** an older child can send an invite alone, but if the other child is younger than that age, their parent still accepts it.
  - Turning Friends on or off (Story 6) stays with the parent at every age.
  - At launch (ages 3–6) no child reaches that age; the rule is ready so growing to older children needs no rebuild.

**6. User Story: The Parent's Friends Section** **As a** parent, **I want** to see and control my child's friends, **so that** I always know who they are.

- **Acceptance Criteria (AC):**
  - In the parent zone, each child has a **Friends** section (from the child's card on the Parent Dashboard, Epic 4):
    - every friend as an avatar face and first name, brothers and sisters first;
    - **Invite a friend** and **I have a code** (Stories 1–2);
    - **Remove** next to each friend (not brothers and sisters), with a short confirmation;
    - a switch, **Friends**, on by default.
  - **Removing** ends the friendship for both children at once. The other family is not told; the friend just leaves both lists.
  - **Friends off:** the Friends button and the friends' sheets (Stories 10–11) disappear for this child, and the child disappears from their friends' lists and sheets. The friendships are kept, so turning it back on brings everything back.
  - **Limit:** at most **20 friends** per child, brothers and sisters not counted.
  - Deleting a child or the account ends all of their friendships.

#### Phase 2: Friends in the Child Zone

**7. User Story: My Friends** **As a** child, **I want** to see all my friends' faces in one place, **so that** I can visit them whenever I like.

- **Acceptance Criteria (AC):**
  - In the Profile tab (Epic 13), a **Friends** button (two little faces) sits beside My Card. It opens **My Friends**.
  - **Each friend:** their avatar's face, first name, streak flame with its number (only when the streak is 1 or more), and league animal (Epic 10).
  - **A fixed order,** so each face keeps its place: brothers and sisters first, then friends in the order they became friends. Never sorted by streak, level or league.
  - Tapping a friend opens their room (Story 8).
  - **No friends yet:** Zakio, voiced: "Friends make Zakio more fun! Ask your parent to add a friend." A big padlock button opens the Parent Gate, then the parent's Invite a friend (Story 1) for this child; afterwards the app returns to My Friends and locks the device again (Epic 6; as in Epic 12, Story 7).

**8. User Story: Visiting a Friend's Room** **As a** child, **I want** to visit my friend's room and leave a heart, **so that** we enjoy each other's rooms.

- **Acceptance Criteria (AC):**
  - The visit follows Epic 13, Story 17: read-only, the garden included once bought, real photos hidden, and tapping an item shows where it comes from.
  - **Two avatars:** the visitor's avatar comes into the room. Both avatars stand in the middle, turned a little toward each other, and wave hi.
  - **Hearts:** exactly as in Epic 13 — one big heart, once per day per room, and the owner sees only the number of hearts, never who gave them. When the heart is given, the room owner's avatar jumps for joy.
  - A big back button returns to My Friends.
  - **Offline:** a room visited before shows its last saved version; one never visited shows Zakio and "We need the internet to visit", with a big Try Again.

**9. User Story: What Friends Can See** **As a** parent, **I want** clear limits on what friends see about my child, **so that** I trust Friends.

- **Acceptance Criteria (AC):**
  - **Friends see:** the first name, the avatar, the level, the league, the streak, the room and the garden (without real photos), the trophies, and the trophy moments of Story 10.
  - **Friends never see:** the last name, age or date of birth, real photos, Zak Coins, hearts' givers, the parents, the account, the phone number or email, the place, or the school.

#### Phase 3: Congratulations

**10. User Story: Congratulating a Friend** **As a** child, **I want** Zakio to tell me when my friend earns a trophy, **so that** I can congratulate them with one tap.

- **Acceptance Criteria (AC):**
  - **The moments:** a friend's new trophy from the three sources of Epic 13, Story 9 — a finished chapter (Epic 7), a league promotion (Epic 10) and a streak milestone (Epic 12).
  - **The sheet:** when the child opens Zakio, a bottom sheet rises over Home:
    - Zakio, voiced: "Your friend got a new trophy! Let's congratulate them!";
    - up to **3 friends** (the newest moments first), each as a face, first name and the trophy's picture;
    - one big **Congratulate** button (a party popper): confetti, a check on each face, and the sheet closes. Each friend shown receives one congratulation for that trophy;
    - a small X closes it without congratulating.
  - **Once each:** a moment is offered once, whether congratulated or closed. Moments older than **3 days** are dropped; more than 3 friends wait for the next opening.
  - The words are voiced without names; the names show under the faces.

**11. User Story: Receiving Congratulations** **As a** child, **I want** to see which friends congratulated me, **so that** I feel my friends are proud of me.

- **Acceptance Criteria (AC):**
  - At the next opening after a congratulation arrives, a bottom sheet rises over Home: Zakio cheering, confetti, the trophy's picture, and the faces and first names of up to 3 friends who congratulated, then "+2" for more.
  - Zakio, voiced: "Your friends congratulated you!" A big "Yay!" button closes it.
  - **Friends are named:** congratulations show who sent them, because both families made the friendship. Hearts stay a number only, from friends too (Epic 13).
  - A congratulation not seen within **7 days** is removed.

**12. User Story: When the Friends' Sheets Show** **As a** child, **I want** friends' news to come calmly, **so that** it never gets in the way.

- **Acceptance Criteria (AC):**
  - **An opening** is starting the app, or coming back to it after at least **30 minutes** away.
  - At most **one** friends' sheet per opening. Received congratulations (Story 11) come before friends' moments (Story 10); the other waits for the next opening.
  - The sheet waits until Home's other opening moments are over — the freeze notice, the broken-streak moment, the Welcome Week gift (Epic 12) — and never shows during a lesson or after the session time has ended (Epic 6).
  - **Offline:** no sheet. It comes at the next opening online, within the 3-day and 7-day limits.

#### An Idea for Later: The Friends' Chalkboard (needs a technical study)

_Not built in this version — written down so it isn't lost._

- **The idea:** every child has a **chalkboard in front of their house**. Any of their friends can come to it and draw with a finger — a heart, a doodle, a word, anything. Whoever comes next sees what friends left there.
- **Before it is built, a technical study must settle:**
  - **Storage:** how a drawing is kept small (lines or a picture), how many drawings a board keeps and for how long, and what it costs — the hardest part.
  - **Who erases:** the board's owner, the parent, or time.
  - **Who sees it:** the owner and their friends only, or Rank visitors too.
  - **Safety:** free drawing between children can carry words, numbers or rude pictures — how the board stays kind and safe, and from what age writing is allowed (Epic 6, Age Rules).

#### Values the Team Can Change Without an Update (Remote Config)

- The friends limit (20) and the open codes per child (20).
- How long an invite lasts (48 hours).
- The opening gap (30 minutes), the friends per sheet (3), how long a moment is offered (3 days) and how long a congratulation is kept (7 days).
- The age for managing friends alone: in the Age Rules list (Epic 6).

#### Dependencies

- **Epic 2 (Authentication):** a signed-in parent accepts an invite.
- **Epic 4 (Parent Dashboard):** the child's Friends section opens from the child's card.
- **Epic 5 (Add New Child):** the first name, the avatar and the date of birth; a new child becomes friends with their brothers and sisters.
- **Epic 6 (Mode Transition):** the Parent Gate and re-locking; the Age Rules; the session time.
- **Epic 7 (Lessons Track):** chapter trophies; Home, where the sheets rise.
- **Epic 10 (Rank):** the league animal and promotion trophies; visits from the leaderboard stay as Epic 13 says.
- **Epic 12 (Loyalty):** the streak and its milestones; the notification rules (the new-friend notification); Home's opening moments, which come first.
- **Epic 13 (Child Profile):** the Profile tab and My Card; room visits and hearts; the trophies.

#### Not in This Epic

- Chat, typing, voice notes, photos, stickers or any message between children.
- Sending coins, items or gifts between children.
- Friend rankings, shared streaks, or any contest between friends.
- Any reward for inviting, for a new family joining, or for having friends.
- Searching for children, friend requests between children, or adding a friend from the Rank leaderboard.
- Seeing who gave a heart.
- A list of sent invites, or cancelling an invite.
- Friends' birthdays, ages or anything about their families.
- Class friends made by a teacher, a friendship animation, "you both have this" matches, and a "new in their room" sparkle — suggested and turned down.
