import 'package:material_ui/material_ui.dart';
import 'package:flutter_lucide/flutter_lucide.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zap/features/app_shell/widgets/quick_actions_sheet.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/features/friends/controllers/friends_feature_state.dart';
import 'package:zap/features/friends/widgets/sheets/friend_detail_sheet.dart';
import 'package:zap/features/profile/widgets/settings/appearance_pickers.dart';
import 'package:zap/features/profile/widgets/settings/connection_routing_sheet.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/features/transfers/history/screens/file_details_screen.dart';
import 'package:zap/features/transfers/history/screens/file_preview_screen.dart';
import 'package:zap/features/transfers/history/widgets/open_in_sheet.dart';
import 'package:zap/features/transfers/history/widgets/transfer_proof_sheet.dart';
import 'package:zap/features/transfers/shared/widgets/text_share_composer.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/widgets/dialogs/app_confirm_dialog.dart';
import 'package:zap/shared/widgets/dialogs/transfer_accept_dialog_verification_code.dart';

import 'screen_preview_fixtures.dart';

/// Opens a sheet, dialog or other state on top of a base screen.
typedef PreviewScript = Future<void> Function(WidgetTester tester);

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 500));
  }
}

BuildContext _context(WidgetTester tester) =>
    tester.element(find.byType(Scaffold).first);

Future<void> _tapText(WidgetTester tester, String text,
    {bool last = false}) async {
  final finder = find.text(text);
  if (finder.evaluate().isEmpty) {
    debugPrint('PREVIEW script: no "$text" on screen');
    return;
  }
  await tester.tap(last ? finder.last : finder.first, warnIfMissed: false);
  await _settle(tester);
}

/// The ⋯ menu's "Select" entry, then three rows ticked as in Figma.
Future<void> _enterSelectMode(WidgetTester t) async {
  await t.tap(find.byIcon(LucideIcons.ellipsis).first, warnIfMissed: false);
  await _settle(t);
  await _tapText(t, 'Select / Bulk Action');
  for (final name in ['Design review final.mp4', '12 files', 'IMG_2041.HEIC']) {
    await _tapText(t, name);
  }
}

final previewScripts = <String, PreviewScript>{
  'auth_sign_in_error': (t) async {
    // Submitting the empty form shows the validation messages.
    await _tapText(t, 'Sign in', last: true);
  },
  'home_quick_actions': (t) async {
    QuickActionsSheet.show(_context(t));
    await _settle(t);
  },
  'send_text_or_link': (t) async {
    TextShareComposer.show(_context(t));
    await _settle(t);
  },
  'friends_details': (t) async {
    final state = Zap.find<FriendsFeatureState>();
    FriendDetailSheet.show(_context(t), state.friends.value.first, state);
    await _settle(t);
  },
  'friends_block_confirm': (t) async {
    // Block sits below the fold of the details sheet, so call it directly.
    final state = Zap.find<FriendsFeatureState>();
    state.blockFriend(state.friends.value.first);
    await _settle(t);
  },
  'history_select': (t) async {
    await _enterSelectMode(t);
  },
  'history_delete_confirm': (t) async {
    await _enterSelectMode(t);
    await _tapText(t, 'Delete', last: true);
  },
  'history_open_with': (t) async {
    OpenInSheet.show(previewHistory().first,
        controller: Zap.find<HistoryFeatureState>());
    await _settle(t);
  },
  'history_receipt': (t) async {
    TransferProofSheet.showForEntry(
        previewHistory().first, Zap.find<HistoryFeatureState>());
    await _settle(t);
  },
  'profile_edit_profile': (t) async {
    await _tapText(t, 'Sheersh Jaiswal');
  },
  'profile_log_out_confirm': (t) async {
    await _tapText(t, 'Log out', last: true);
  },
  'profile_connection_routing': (t) async {
    ConnectionRoutingSheet.show(_context(t));
    await _settle(t);
  },
  'profile_theme': (t) async {
    ThemePickerSheet.show(_context(t));
    await _settle(t);
  },
  'receive_verify_nearby': (t) async {
    Zap.dialog<bool>(
      AppConfirmDialog(
        title: VerificationDialogTitle(title: AppCopy.text('ui584b2813')),
        content: const VerificationCodeBody(
          message: 'Confirm this code matches on Aditi’s MacBook.',
          code: '482 913',
        ),
        primaryLabel: 'Match',
        onPrimary: () {},
        secondaryLabel: AppCopy.text('ui35afca3b'),
        onSecondary: () {},
      ),
    );
    await _settle(t);
  },
};

/// Screens that read their item from route arguments, so they need a router.
GoRouter previewRouter(String key) => GoRouter(
      navigatorKey: appRootNavigatorKey,
      routes: [
        GoRoute(path: '/', builder: (_, __) => const SizedBox.shrink()),
        GoRoute(
            path: '/file',
            builder: (_, __) => key == 'history_file_preview'
                ? const FilePreviewScreen()
                : const FileDetailsScreen()),
      ],
    );
