### Epic 2: Authentication & Parent Account Management (Passwordless Phone & Social Auth)

**Description:** This epic covers how parents securely create an account and log in using a frictionless, passwordless phone number authentication flow (via SMS/WhatsApp OTP) alongside social logins (Apple and Google). Removing passwords completely eliminates recovery flows and drastically lowers the entry barrier while capturing necessary parental data.

#### 1. User Story: Auth Landing & Unified Entry

**As a** parent who has finished or skipped the introduction,**I want** a simple, unified entry screen using my phone number or social account,**so that** I can get started immediately without remembering passwords or deciding between complex login/signup forms.

- **Acceptance Criteria (AC):**
  - The screen must display the Zakio logo and a welcoming, trustworthy message.
  - **Phone Input Field:** Display a prominent phone number input field with a country code selector (defaulting to Egypt `+20`, with search capability for other MENA/global country codes).
  - **Primary CTA:** A prominent button labeled "Continue" (disabled until a valid phone number length is entered).
  - **Social Logins:** Display direct social login buttons below a subtle divider ("Continue with Google", "Continue with Apple").
  - **Legal Consent:** Include a subtle notice at the bottom: _"By continuing, you agree to our Terms of Service and Privacy Policy"_ with clickable links.

#### 2. User Story: Phone OTP Verification (Unified Login & Sign Up)

**As a** parent entering my phone number,**I want** to verify my identity using a 6-digit One-Time Password (OTP),**so that** the system automatically logs me in if I have an account, or takes me to profile setup if I am new.

- **Acceptance Criteria (AC):**
  - Upon tapping "Continue" on the landing screen, send a 6-digit OTP via SMS (or WhatsApp) and navigate to the OTP Verification screen.
  - Display the entered phone number at the top with a small "Edit" icon in case the parent made a typo.
  - Display a 6-box numeric input layout with **Auto-Fill / SMS Retriever** support so the code populates automatically upon receipt.
  - **Resend Timer:** Display a countdown timer (e.g., "00:59"). The "Resend Code" button remains disabled until the timer hits zero.
  - **Error Handling:** If an incorrect code is entered, shake the input boxes, highlight them in coral/red, and display: _"Invalid code. Please try again."_
  - **Smart Routing on Success:**
    - _Existing User:_ If the phone number already exists in the database, log the user in immediately and route to the Home Dashboard.
    - _New User:_ If this is a brand-new phone number, route the user to the "Complete Your Profile" screen (Story 3).

#### 3. User Story: New User Profile Completion (Phone & Social)

**As a** new parent user (via Phone OTP or Social Login),**I want** to fill in my basic parental details once after verifying my identity,**so that** my account is properly configured to manage my children's learning.

- **Acceptance Criteria (AC):**
  - This screen is triggered for all first-time users (whether they authenticated via Phone OTP, Google, or Apple).
  - **Form Fields:**
    - Full Name (Text input – pre-filled if retrieved from Google/Apple, mandatory).
    - Age / Date of Birth (Date picker or numeric input – must validate that the user is 18+).
    - Gender (Dropdown/Selector: Male, Female, Prefer not to say).
    - Religion (Dropdown, marked explicitly as **Optional**).
    - Email Address (Optional if registered via Phone; pre-filled or mandatory if registered via Social Login).
  - **Primary CTA:** A prominent button labeled "Complete Setup" (remains disabled until all mandatory fields are valid).
  - Upon submission, save the profile to Supabase, establish an active session, and route directly to the Home Dashboard.

#### 4. User Story: Social Login Direct Authentication

**As a** parent preferring social login,**I want** to authenticate using my Google or Apple account,**so that** I can access the app with a single tap.

- **Acceptance Criteria (AC):**
  - Upon tapping "Continue with Google" or "Continue with Apple", trigger the native OS authentication modal.
  - **Existing User:** If the social ID/email is already linked to an existing Zakio profile, log the user in immediately and route to the Home Dashboard.
  - **New User:** If it is a first-time login, route to the "Complete Your Profile" screen (Story 3) with available provider data pre-filled.

### Improvisations & Suggestions for the Passwordless Auth Flow:

1. **WhatsApp OTP Option:** In Egypt and the MENA region, SMS delivery can occasionally be delayed by telecom operators. Offering a fallback option after the timer ends (e.g., _"Send code via WhatsApp"_) drastically improves conversion rates.
2. **Biometric Session Lock (Face ID / Touch ID):** Since there is no password, once a parent is logged in, keep their session active indefinitely. However, add an optional Biometric prompt when switching from "Child Mode" back to "Parent Mode" so the child cannot access parental settings.
3. **Numeric Keypad & Auto-Advance:** Tapping the phone field or OTP boxes must strictly trigger the numeric keypad, and typing each OTP digit must automatically advance focus to the next box, auto-submitting on the 6th digit without requiring an extra "Verify" tap.
