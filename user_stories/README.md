# User Stories — Product Backlog

This folder is the **business backlog** for Zakio. Each subfolder is one **business
feature** — the place where its original inputs, its user stories and acceptance criteria,
its implementation notes and its change history live. A folder is created only when the owner
starts a new feature; general work (setup, tooling, infrastructure, rules, refactors) never
gets one.

> **Working rule:** before any task, read the affected feature's three story files in full
> (its `attachments/` only when a new user story starts or the owner points to something
> new). After the task, update `business.md` / `technical.md` if anything changed,
> and **always** add a dated line to `backlog.md`. The owner never edits these files — agents
> keep them in sync. Full rule: `.ai/rules/user_stories_sync.md`. File shapes:
> `.ai/templates/user_story_files.md`.

## How each feature folder is organized

```
<feature>/
├── business.md      ← agent-owned
├── technical.md     ← agent-owned
├── backlog.md       ← agent-owned
└── attachments/     ← owner-owned, read-only for agents
```

| Item | Owner | Purpose |
|------|-------|---------|
| `attachments/` | Owner | The inputs the owner brings when a story starts or something new comes up: the initial user story (owner or BA), UI designs, API contracts, PDFs, notes. Agents read them only when a new user story starts or the owner points to something new; they never change anything inside. |
| `business.md` | Agent | The **business/product** view of what is built: overview, roles, user stories with acceptance criteria, business rules, metrics, dependencies, non-goals, what is not built yet. **No** technology or code. |
| `technical.md` | Agent | The **developer** view: real pages, cubits, managers, data paths, flows, edge cases, security, platform notes. Conceptual prose — **no code snippets**. |
| `backlog.md` | Agent | The **change log**: one dated line per change, newest first: `- YYYY-MM-DD — <what changed>`. |

The three story files start empty and are written **while the feature is implemented**,
from the attachments plus what was actually built.

Folder names are `<n>_<feature>`: the feature's number in the Trello Epics order, then lowercase
snake_case (for example `1_introduction`), so the folders sort like the board. Folders that are
not on the board (`security`, `monitoring`, `branding_and_theme`, `release`) have no number.

## Feature index

| Folder | Feature | What it delivers (business view) | Status |
|--------|---------|----------------------------------|--------|
| `1_introduction` | Introduction and First-Time Onboarding | The first experience from app launch to the hand-off to sign-in: a living branded splash that routes each user to the right place, and four animated intro pages where Zakio shows parents the app's educational value. | Built — sign-in hand-off temporary, analytics not sent yet |
| `2_authentication` | Authentication | Parents create an account and sign in without a password — a phone number with a one-time code (SMS or WhatsApp), or Google / Apple — then complete their profile once. | Not built yet |
| `3_parent_welcome_survey` | Parent Welcome Survey | Three quick tap-only questions right after a new account (how they found Zakio, their goal, daily play time), skippable, so the business learns how to advertise and what parents want. | Not built yet |
| `4_parent_dashboard_and_children_list` | Parent Dashboard & Children List | The parent's home: plan badge, settings and notifications on top; a card per child (level, streak, freezes) that expands into skill analytics and a teacher's note, a button into the lessons, and adding another child (one child on the free plan). | Not built yet |
| `5_add_new_child_process` | Add New Child & Adaptive Placement Test | Adding a child: details and avatar, accessibility needs, a quick baseline, the parent's pledge not to help, a stress-free adaptive placement test for the child, and positively framed results. | Not built yet |
| `6_parent_child_mode_transition_and_security` | Parent-Child Mode Transition & Security | The safe hand-over from the parent's dashboard to the child's play space: the child stays in a locked, distraction-free space, and going back to the parent's controls needs strict authentication; the Age Rules say from what age a child does each parent-only action alone. | Not built yet |
| `7_lessons_track` | Lessons Track (Child Home Track) | The child's learning map: a vertical, bottom-to-top path of educational levels (years / grades) and chapters (weeks), followed in order, with simple revision of past lessons. | Not built yet |
| `8_lesson_activities` | Lesson activities | To confirm — the Trello card has no description yet. | Not built yet |
| `9_end_lesson_actions` | End Lesson Actions & Reward Sequence | The screen after a lesson: immediate feedback and rewards delivered by a satisfying step-by-step animation, without complex data. | Not built yet |
| `10_rank` | Rank (Zakio Leagues) | A weekly league of 30 players of the same rank: the weekly reset status, the track of animal tiers and the leaderboard zones — a positive, safe competition. | Not built yet |
| `11_mystery_box` | Mystery Box & Loot Reveal | The shared reward reveal, triggered by rank promotions, chapter completions and daily tasks: anticipation, haptics, a multi-tap opening and tier celebrations, then back to where the child was. | Not built yet |
| `12_loyalty` | Loyalty (Daily Streak, Reminders, Welcome Week & Weekly Report) | What brings the child back every day: a daily streak counted in days, with streak freezes, a kind earn-back and milestone celebrations; a streak screen and a shareable streak card; few, named reminders to the parent, including a last-call countdown; Welcome Week gifts; and a weekly report for the parent with screen time. | Not built yet |
| `13_child_profile` | Child Profile — My Room (Avatar, Room, Garden & Visits) | The child's own place and profile: a cartoon avatar that looks like them, a room that starts empty and is furnished spot by spot with Zak Coins earned by learning, a trophy shelf, a garden opened later, visits with hearts, a shareable picture, gifts from the parents, Zakio's visits and birthday celebrations, a living window, a room album and calm room sounds. | Not built yet |
| `14_shop` | Shop (The Zakio Market) | The child's tab for spending the Zak Coins earned by learning — room and garden items, avatar clothes and Streak Freezes — in a soft little market where Zakio is the seller at every stall, with a goal the app sets for them (and shows young children's parents), new and seasonal collections with offers, a magical purchase animation, and every purchase checked by the server. No real money. | Not built yet |
| `15_friends` | Friends (Parent-Made Friendships, Visits & Congratulations) | Friends made only by parents, family to family, with one-time invite codes and links that clean up by themselves; brothers and sisters are friends automatically; a friends list in the Profile tab, room visits with both avatars and hearts, and a one-tap congratulation when a friend earns a trophy. No chat, no rewards, no rankings between friends; older children manage their friends by the Age Rules. | Not built yet |
| `16_get_premium_plan` | Get Premium Plan | To confirm — the Trello card has no description yet. | Not built yet |
| `17_teachers_dashboard` | Teachers Dashboard | To confirm — the Trello card has no description yet. | Not built yet |
| `18_subjects_arch_and_placement_with_machine_learning_model` | Subjects Architecture & Placement with a Machine Learning Model | To confirm — the Trello card has no description yet. In the owner's words: the subjects and their topics, and the AI model that runs them. | Not built yet |
| `security` | Security | Every protection for families' data, the online services and the bill. Today: genuine-app protection — only the real Zakio app on a real Android phone or iPhone can reach the online services; invisible to families. | Built — not enforced yet |
| `monitoring` | Monitoring | Every way the team learns the app broke for a family. Today: automatic crash reporting on Android and iPhone, readable despite scrambled code. | Built |
| `branding_and_theme` | Branding and Theme | One look on every screen built from the Zakio brand — light by default, dark with the phone — the Zakio app icon, buttons that press down with a vibration, the ZAKIO letters, and Zakio the mascot drawn and animated by the app (idle life, hello, walk, celebrate, sad, ta-da, think, hop, point) in little animated worlds any screen can show. | Built |
| `release` | Release | One step ships each new version to Google Play internal testers and TestFlight, with scrambled code and crash-report keys sent first. | Built — 1.0.0+1 shipped to testing |

Add a row here whenever the owner starts a new feature and its folder is created.
