### Epic 7: Add New Child Process & Adaptive Placement Test

**Description:** This epic covers the end-to-end journey of adding a new child profile. It starts with gathering basic data and accessibility needs from the parent, preparing the parent to allow the child to be tested fairly, executing a dynamic, multi-subject placement test without penalizing the child, and finally displaying a positively framed cognitive analysis.

#### Phase 1: Parent Data Entry & Cognitive Baseline

1. **User Story: Basic Information & Avatar Selection** **As a** parent, **I want** to input my child's basic details and select an avatar, **so that** I can create a personalized profile for them.

- **Acceptance Criteria (AC):**
  - The screen displays input fields for: Child's Name, Date of Birth, and Gender.
  - **Date of Birth (mandatory):** day, month and year, saved with the child. The child's age is worked out from it, and it drives Zakio's birthday celebration (Epic 13, Child Profile).
  - **Dev Note / UI:** Display an informative tooltip next to the "Date of Birth" field stating: _"Age does not affect the game's difficulty; our smart test determines their actual level."_
  - **Quick Avatar:** Instead of a fixed list of avatars, the parent sets the child's starting look in a few taps on the cartoon avatar — boy or girl (from the Gender field), skin tone, hair style and hair colour. A ready look is pre-selected, so this takes seconds. The child completes it later in their room (Epic 13, Child Profile).
  - The "Next" button remains disabled until all mandatory fields are filled (the avatar always has a ready look).

1. **User Story: Accessibility Needs Assessment** **As a** system, **I want** to ask the parent if the child has any physical or cognitive challenges, **so that** I can dynamically adjust the app's UI/UX to accommodate their specific needs.

- **Acceptance Criteria (AC):**
  - Display a screen asking: "Does [Child's Name] have any challenges we should consider to make their experience better?"
  - Options include checkboxes: None, Visual Impairment / Color Blindness, Motor Skills / Touch Difficulty, Cognitive Delay.
  - **Logic Rule:** If "Visual Impairment" is selected, the system sets a flag to enable **High Contrast Mode** and remove color-based questions during the test.
  - **Logic Rule:** If "Motor Skills" is selected, the system sets a flag to enable **Large Touch Areas** (oversized buttons) for all interactive elements.

1. **User Story: Cognitive Baseline Questionnaire** **As a** system, **I want** to ask the parent quick "Yes/No" questions about the child's current abilities, **so that** I can build a first picture of the child's skills and decide where the Placement Test starts for each skill, or start them directly at Level 1.

- **Acceptance Criteria (AC):**
  - Display sequential, single-screen questions to avoid overwhelming the parent.
  - Questions target basic milestones (e.g., "Can they read simple words?", "Can they identify basic colors?", "Can they name common animals?", "Can they tell an orange from a banana?"). Each question is linked to the specific skill it checks.
  - **Smart Baseline Logic (no fixed percentage):** The system reads the answers as a skill profile, not as an overall score. A child who cannot read yet but can tell an orange from a banana gets a different starting point than a child who can read but cannot tell them apart.
  - Each skill starts where its answers point: a "No" starts that skill from the very basics; a "Yes" lets the Placement Test start that skill higher and search for the child's real level there.
  - **Bypass Logic:** Only if the answers place the child at the very basics in every skill, bypass the Placement Test entirely. Display a success screen: _"Great! [Child's Name]'s journey will start from the very basics to build a strong foundation,"_ and route to Phase 4.
  - Otherwise, proceed to Phase 2 (Parent Instructions); the Placement Test then starts each skill where the parent's answers point.
  - _To confirm:_ the full question list, the skill each question checks, and whether a skill answered "No" is still tested or starts at the basics without testing.

#### Phase 2: Parent Instructions & The Pledge

1. **User Story: Parent Warning & The "Magic Skip" Explanation** **As a** parent, **I want** clear instructions on how the test works, **so that** I know what to expect and how to support my child without interfering.

- **Acceptance Criteria (AC):**
  - Display a clean, authoritative UI explaining three key points:
    1. The test duration varies based on the child's responses.
    2. **Strict Warning:** Do NOT help the child answer. Helping will place them in a level too difficult for them, causing frustration later.
    3. **The Magic Skip:** Instruct the parent to tell the child to use the "Magic Skip" button if they don't know the answer, instead of guessing randomly.

1. **User Story: The Parent Pledge (Anti-Intervention Lock)** **As a** system, **I want** to physically engage the parent to commit to not helping their child, **so that** I can ensure the highest accuracy of the placement test data.

- **Acceptance Criteria (AC):**
  - Instead of a standard "Next" button, display a large button labeled: _"I pledge to let my child make mistakes so they can learn."_
  - **Interaction:** Require a "Long Press" (press and hold for 3 seconds) on this button.
  - Display a filling progress bar on the button and trigger haptic feedback (vibration) as it fills.
  - Upon completion, transition to the Hand-off screen: "Please hand the device to [Child's Name] now."

#### Phase 3: The Adaptive Placement Test (Child Sandbox)

1. **User Story: Test UI & The "Magic Skip" Button** **As a** child, **I want** a stress-free testing environment without lives or hearts, and a fun way to skip hard questions, **so that** I don't feel afraid of failing.

- **Acceptance Criteria (AC):**
  - The test UI must NOT display any "Hearts", "Lives", or "Red X" error states.
  - **The Magic Skip:** Persistently display a prominent button featuring the Zakio mascot shrugging 🤷‍♂️.
  - When tapped, record the question as "Unknown/Skipped", play a magical sound effect, and smoothly transition to the next question.
  - Ensure any accessibility flags from Story 2 (High Contrast, Large Buttons) are actively applied here.

1. **User Story: Multi-Subject Adaptive Algorithm** **As a** system, **I want** to test the child across multiple subjects independently, adjusting the difficulty based on their real-time answers, **so that** I can find their exact skill ceiling for each specific category.

- **Acceptance Criteria (AC):**
  - Start the test with extremely easy "Ice-breaker" questions to build confidence.
  - Randomize questions across different categories (Math, Science, Logic, Reading).
  - **Independent Scaling:** If a child answers a Math question wrong, the next Math question becomes easier, but if they answer a Science question correctly, the next Science question becomes harder.
  - **Stop Condition:** The test automatically concludes when the algorithm identifies the child's "Ceiling" (e.g., failing or skipping 3 consecutive questions at a specific difficulty level) in at least 3 main categories.

1. **User Story: Brain Breaks & Positive Reinforcement** **As a** child, **I want** to be encouraged after every answer and get short breaks, **so that** I stay focused and happy during the long test.

- **Acceptance Criteria (AC):**
  - Provide immediate positive visual feedback (e.g., floating stars, subtle applause sound) regardless of whether the answer is right or wrong.
  - **Brain Breaks:** After every 5 to 7 questions, pause the test for exactly 3 seconds. Display a fun, full-screen animation (e.g., Zakio taking a deep breath, or a balloon inflating) with an audio voiceover: "You are doing amazing! Take a deep breath!"

#### Phase 4: Results & Onboarding Completion

1. **User Story: Test Completion & Secure Hand-back** **As a** system, **I want** to lock the screen when the test finishes, **so that** the child cannot accidentally navigate into the parent's dashboard or see complex analytics.

- **Acceptance Criteria (AC):**
  - When the stop condition is met, display a celebratory "All Done!" screen for the child.
  - Include a prompt: "Please give the phone back to Mom/Dad."
  - Require the Parent PIN or Biometric Authentication (Face ID/Touch ID) to unlock the device and view the results.

**10. User Story: The Superpower Map (Positive Results Framing)** **As a** parent, **I want** to see the results of the placement test framed positively, **so that** I feel encouraged to start my child's learning journey on Zakio.

- **Acceptance Criteria (AC):**
  - After unlocking, display a screen titled: _"We discovered [Child's Name]'s Superpowers!"_
  - Display the **Radar Chart** (Spider web chart) mapping out their baseline skills across Math, Logic, Language, etc.
  - **Positive Text Logic:** * Identify their highest score and display: _"Current Superpower: [Highest Subject]"_.
    - Identify their lowest score and display: _"Next Big Adventure: We designed a custom path to make them a genius in [Lowest Subject]"_.
  - Display a primary CTA button: _"Start The Journey"_.
  - Upon tapping, route the parent to the Home Dashboard, where the new child's card is now successfully added to the Children List.

**11. User Story: Reminders Permission (First Child Only)** **As a** system, **I want** to ask the parent to turn on reminders right after their first child is added, **so that** the parent understands what the reminders are for and is more likely to allow them.

- **Acceptance Criteria (AC):**
  - Triggered once, when the parent taps "Start The Journey" after adding their **first** child, before the Home Dashboard opens. Not shown for later children, nor when notifications are already allowed.
  - Display a friendly screen with the Zakio mascot: _"We'll remind you when it's [Child's Name]'s learning time, so their streak keeps growing."_
  - **"Turn on reminders"** (primary) opens the phone's own notification permission dialog. **"Not now"** (secondary) skips it without asking.
  - Either way, continue to the Home Dashboard. The reminder rules themselves live in the Loyalty epic (Epic 12).
