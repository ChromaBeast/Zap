import 'package:flutter/widgets.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:zap/features/app_shell/models/nav_badge_state.dart';
import 'package:zap/l10n/app_copy.dart';

typedef MainScreenDestination = ({IconData icon, String label, int count});

/// Tab destinations shared by the phone nav bar and the desktop rail, so both
/// stay in the same order with the same labels and badges.
List<MainScreenDestination> mainScreenDestinations(NavBadgeState badges) => [
      (
        icon: LucideIcons.house,
        label: AppCopy.text('ui52f50eae'),
        count: badges.attentionTransfers,
      ),
      (
        icon: LucideIcons.users,
        label: AppCopy.text('ui63cc7b7a'),
        count: badges.friendsTabBadge,
      ),
      (
        icon: LucideIcons.rotate_ccw_clock,
        label: AppCopy.text('ui7d96597f'),
        count: badges.historyTabBadge,
      ),
    ];

/// Label for the primary share action next to the tabs.
String get mainScreenShareLabel => AppCopy.text('ui4f856dd8');
