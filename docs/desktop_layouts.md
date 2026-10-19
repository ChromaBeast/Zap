# Desktop layouts

The macOS and Windows app share Flutter page layouts. MainScreenNavigation
keeps a sidebar at window widths of 600 logical pixels or more. Below that,
all destinations remain available in the bottom navigation. Tablet/mobile
navigation retains the existing 1100-pixel rail breakpoint.

The sidebar has an accessible expand/collapse button, labeled destinations
when expanded, destination tooltips when collapsed, request/transfer badges,
and keyboard-operable quick actions. Its expanded state is stored locally
under desktop_sidebar_expanded. Resizing and toggling preserve the page
subtree. Selection and badge updates rebuild the navigation with the page.

The main page receives the available width beside the sidebar. Home uses
its actual inner constraints for split panes. Standalone forms, file details,
notifications, and account data have readable maximum widths. Empty states
and onboarding content can scroll in short windows.
The file-selection footer sizes to its content; its header can scroll away
so selected files remain reachable even in a short window.
System text scaling remains enabled for page content and actions; decorative onboarding previews
are treated as illustrations and do not scale their miniature labels.

## Verification

The desktop widget matrix checks both platform settings at 700×520, 900×600,
1280×720, and 1920×1080 logical pixels with normal and 150% text. It covers
authentication, handle setup, verification/update gates, onboarding, setup,
Home, Friends, History, notifications, friend search, file selection,
QR display/manual connection, profile, settings, account data, privacy,
file details, and previews. Populated fixtures include long names and paths,
an APK selection, and an active transfer. Sidebar tests check persistence,
selection, badges, available width and page identity across resizing.

Run the focused suites:

```sh
flutter test test/features/app_shell/main_screen_navigation_test.dart
flutter test test/features/app_shell/screens/main_screen_rendering_test.dart
flutter test test/features/auth/screens/auth_screens_rendering_test.dart
flutter test test/features/profile/settings_screen_test.dart
```

Also inspect a native Mac window at wide and minimum size, in both sidebar
states, and exercise keyboard navigation. Native Windows window-manager and
DPI behavior requires a Windows host; widget platform overrides check shared
layout behavior, not the operating system itself.
