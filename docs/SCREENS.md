**Screens Overview**

> **Status note:** Screen statuses in this document are outdated and not maintained against the code. The Radar and Global Search screens described below are **not implemented** (planned only). Treat this document as historical intent, not a spec.

This document describes the purpose and main UI elements of each screen in the app (source file links included).

- **Show QR (Purpose):** Displays your device connection QR code, allows copying the connection code, and toggling extra details.
  - **File:** [lib/features/transfers/qr_share/screens/show_qr_screen.dart](lib/features/transfers/qr_share/screens/show_qr_screen.dart)
  - **Main UI:** `CustomAppBar`, QR render area, copy button, not-ready / ready states.

- **Scan QR (Purpose):** Scans another device's QR code or lets the user enter a connection code manually; handles scanning state and errors.
  - **File:** [lib/features/transfers/qr_share/screens/scan_screen.dart](lib/features/transfers/qr_share/screens/scan_screen.dart)
  - **Main UI:** `CustomAppBar`, scanning progress UI, error messages, "Scan Again" and "Enter Code Manually" actions.

- **History (Purpose):** Shows transfer history timeline with analytics and bulk actions (resend / remove / delete files).
  - **File:** [lib/features/transfers/history/screens/history_screen.dart](lib/features/transfers/history/screens/history_screen.dart)
  - **Main UI:** `HistoryHeader`, analytics card, `HistoryTimelineList`, `EmptyStateWidget`, bulk-action footer.

- **File Selection (Purpose):** UI for selecting files to send: categories, add-files zone, selected files list, and send actions.
  - **File:** [lib/features/transfers/file_selection/screens/file_selection_screen.dart](lib/features/transfers/file_selection/screens/file_selection_screen.dart)
  - **Main UI:** `CustomAppBar`, `CategoryChipsRow`, `AddFilesZone`, `SelectedFilesList`, `TransferActionButtons` and discard confirmation.

- **Transfer Setup Checklist (Purpose):** Walkthrough of needed permissions and services (storage, camera, network, WebRTC, notifications).
  - **File:** [lib/features/profile/screens/setup_checklist_screen.dart](lib/features/profile/screens/setup_checklist_screen.dart)
  - **Main UI:** `SetupChecklistTile` entries, progress card, system settings shortcut.

- **Settings (Purpose):** App settings hub in a single continuous scrollable view organized by category: Transfers (default directories, duplicate policy, silent receive), Connection (transport overrides, bandwidth limits), Appearance (theme mode, dynamic accent color), Notifications (alerts, quiet hours), Privacy & Discovery (searchability, presence), Account & Security (data export, account deletion), Setup, and Support & About.
  - **File:** [lib/features/profile/screens/settings_screen.dart](lib/features/profile/screens/settings_screen.dart)
  - **Main UI:** `CustomScrollView` with modular cards (`TransfersSettingsCard`, `ConnectionSettingsCard`, `AppearanceSettingsCard`, `NotificationsSettingsCard`, `PrivacySettingsCard`, `AccountSettingsCard`, `SetupSettingsCard`, `SupportSettingsCard`) and version label.

- **Profile (Purpose):** Streamlined, focused user profile view showing avatar, account handle, storage summary, transfer statistics, a direct entry to Settings, and logout.
  - **File:** [lib/features/profile/screens/profile_screen.dart](lib/features/profile/screens/profile_screen.dart)
  - **Main UI:** `AppAvatar`, display name and handle, `ProfileStatsRow`, `StorageCard`, single settings navigation tile, and sign-out button.

- **Privacy Policy (Purpose):** Displays the app privacy policy and contact actions.
  - **File:** [lib/features/profile/screens/privacy_policy_screen.dart](lib/features/profile/screens/privacy_policy_screen.dart)
  - **Main UI:** Static policy sections, contact copy button.

- **Account & Data (Purpose):** Request user data export, download last export, and delete account (with password confirmation).
  - **File:** [lib/features/profile/screens/account_data_screen.dart](lib/features/profile/screens/account_data_screen.dart)
  - **Main UI:** Export controls, download button, password input and delete-action flow.

- **Onboarding (Purpose):** First-run walkthrough with pages highlighting core app benefits and a finish/skip flow.
  - **File:** [lib/features/onboarding/screens/onboarding_screen.dart](lib/features/onboarding/screens/onboarding_screen.dart)
  - **Main UI:** `PageView` pages, page indicators, primary CTA (Continue/Finish), optional "Run Setup Checklist".

- **Friends (Purpose):** Tabbed interface for friends and friend requests; quick action to find people.
  - **File:** [lib/features/friends/screens/friends_screen.dart](lib/features/friends/screens/friends_screen.dart)
  - **Main UI:** `TabBar` with `FriendsTab` and `RequestsTab`, floating action button to add/find people.

- **Add Friend / Find People (Purpose):** Search and add people by email/username/invite link or QR; shows search results and QR generator.
  - **File:** [lib/features/friends/screens/add_friend_screen.dart](lib/features/friends/screens/add_friend_screen.dart)
  - **Main UI:** discovery mode chips, search field, results list, QR scan/generate area, action buttons for invite/request/block.

- **Radar (Purpose):** Discover nearby devices and people; filter by segment, search, and trigger direct-send to selected targets.
  - **File:** [lib/features/app_shell/screens/radar_screen.dart](lib/features/app_shell/screens/radar_screen.dart)
  - **Main UI:** search field, filter chips, sections for My Devices / People / Guests, `_RadarSection` lists, refresh action.

- **Main Shell (Purpose):** App shell with bottom navigation — hosts `Home`, `Radar`, `Friends`, and `History` screens and manages lifecycle presence.
  - **File:** [lib/features/app_shell/screens/main_screen.dart](lib/features/app_shell/screens/main_screen.dart)
  - **Main UI:** `NavigationBar` with badges, page switching, app lifecycle handlers for presence and connectivity.

- **Home (Purpose):** Primary landing screen showing quick actions, discovery mode, device picker, active transfers, and past activity.
  - **File:** [lib/features/app_shell/screens/home_screen.dart](lib/features/app_shell/screens/home_screen.dart)
  - **Main UI:** `HomeHeader`, `ActionButtonsSection`, `DevicePickerSection`, `ActiveTransfersSection`, `PastActivitySection`.

- **Global Search (Purpose):** Search across devices, friends, and history with debounced queries and deep navigation of results.
  - **File:** [lib/features/app_shell/screens/global_search_screen.dart](lib/features/app_shell/screens/global_search_screen.dart)
  - **Main UI:** search `TextField`, debounced results list, navigation into Home/Friends/History.

- **Verify Email (Purpose):** Verification flow UI to resend verification emails and check verification status.
  - **File:** [lib/features/auth/screens/verify_email_screen.dart](lib/features/auth/screens/verify_email_screen.dart)
  - **Main UI:** `VerifyEmailNoticeCard`, resend action, "Check Again" button, sign out link.

- **Sign Up (Purpose):** Create a new account with full name, unique @username (with live debounced check), email, password with strength meter, confirmation, and terms agreement.
  - **File:** [lib/features/auth/screens/signup_screen.dart](lib/features/auth/screens/signup_screen.dart)
  - **Main UI:** `AuthShell`, `SignupForm`, `SignupIdentityFields` (Name, `HandleSetupFields`, Email with focus traversal), `SignupPasswordFields`, and `SignupActions`.

- **Handle Setup (Purpose):** Dedicated screen to choose/claim a unique @username for the account, with live availability feedback, searchability toggle, and focus chaining.
  - **File:** [lib/features/auth/screens/handle_setup_screen.dart](lib/features/auth/screens/handle_setup_screen.dart)
  - **Main UI:** `AuthShell`, `HandleSetupFields` (with `HandleAvailabilityField` and discovery `AppToggle`), and submit button.

- **Login (Purpose):** Sign in with email/password, link to forgot password and signup.
  - **File:** [lib/features/auth/screens/login_screen.dart](lib/features/auth/screens/login_screen.dart)
  - **Main UI:** `AuthShell` with email/password fields, "Forgot Password" link, login button.

- **Forgot Password (Purpose):** Request a password reset link via email.
  - **File:** [lib/features/auth/screens/forgot_password_screen.dart](lib/features/auth/screens/forgot_password_screen.dart)
  - **Main UI:** email input, send-reset CTA, back to login link.

If you'd like, I can: 
- Add short screenshots or example UI snippets for each screen.
- Generate a navigational map (routes -> screens) or annotate each screen with the key controllers/services used.
