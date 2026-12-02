### Epic 3: Parent Welcome Survey (Analytics Form)

**Description:** After the parent creates a new account, we want to ask them 3 simple questions. This helps the business know how to advertise better and understand what parents want. We must make this very fast and easy so the parent does not get bored and leave the app.

#### 1. User Story: Showing the Survey at the Right Time

**As a** system, **I want** to show the survey only one time right after the parent makes a new account, **so that** we can collect fresh data before they start adding their children.

- **Acceptance Criteria (AC):**
  - Show this screen immediately after the user taps "Create Account" in the Sign-Up process.
  - Do NOT show this screen to users who are logging in to an old account.
  - Show a progress bar at the top (e.g., "Step 1 of 3") so the parent knows it will be very quick.
  - **Skip Option:** Include a clear "Skip" button at the top right corner. If the user taps "Skip," close the survey and send them directly to the "Children List" screen.

#### 2. User Story: Question 1 - Marketing Source (How did you find us?)

**As a** business owner, **I want** to ask the parent where they heard about Zakio, **so that** I know which ads or marketing methods bring in the most users.

- **Acceptance Criteria (AC):**
  - **Title text:** "How did you hear about Zakio?"
  - **UI Design:** Use large, easy-to-tap cards for the answers (do not use small circle buttons).
  - **Answer options:**
    - Facebook / Instagram
    - Search on the App Store / Google Play
    - A friend or family member told me
    - From a school or teacher
    - Other
  - **Action:** When the user taps an answer card, it should highlight, and the screen should automatically slide to the next question.

#### 3. User Story: Question 2 - Parent Goals (What do you want to achieve?)

**As a** product manager, **I want** to know why the parent downloaded the app, **so that** we understand what features are most important to our users.

- **Acceptance Criteria (AC):**
  - **Title text:** "What is your main goal for your child today?"
  - **UI Design:** Show small, beautiful icons next to each answer to make it easy to read quickly.
  - **Answer options:**
    - Make their brain stronger (Logic & Memory)
    - Help them learn new words and language
    - Improve their focus and attention
    - Just looking for fun and safe screen time
  - **Action:** Allow the user to pick only ONE answer. Automatically slide to the next question when they tap.

#### 4. User Story: Question 3 - Screen Time (How long should they play?)

**As a** system, **I want** to ask the parent how much time the child is allowed to play every day, **so that** we can use this data later if we want to add a "Time Limit" feature to the app.

- **Acceptance Criteria (AC):**
  - **Title text:** "How much time should your child spend on Zakio daily?"
  - **Answer options:**
    - 10 - 15 minutes
    - 15 - 30 minutes
    - More than 30 minutes
  - **Action:** Because this is the last question, show a big "Finish" button at the bottom of the screen.

#### 5. User Story: Saving the Data & Moving Forward

**As a** system, **I want** to save the parent's answers in the database securely, **so that** the business team can view reports on this data later.

- **Acceptance Criteria (AC):**
  - When the user taps "Finish", show a very fast "Thank You!" message with a smiling animation.
  - Send the 3 answers to the database and link them to this parent's account.
  - Automatically take the user to the "Children List" screen.
  - Ensure that if the internet drops while saving, the app does not freeze. It should just send the user to the next screen anyway.

---

### Suggestions to Make This Even Better:

- **Keep it to 3 questions maximum:** Parents are busy. If you ask 5 or 6 questions, they will close the app. Three questions are perfect.
- **Make it look like a game:** Even though this is for the parent, use fun colors and smooth sliding animations. It sets a happy mood before they even add their child.
- **Do not force typing:** Notice that none of these questions ask the user to type on the keyboard. Tapping buttons is much faster and keeps the user happy.
