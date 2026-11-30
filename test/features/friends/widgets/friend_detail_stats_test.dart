import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/app/providers/feature_providers.dart';
import 'package:zap/features/friends/models/friend_model.dart';
import 'package:zap/features/friends/widgets/sheets/friend_detail_stats.dart';
import 'package:zap/features/transfers/history/controllers/history_feature_state.dart';
import 'package:zap/shared/database/database.dart';
import 'package:zap/shared/state/zap.dart';
import 'package:zap/shared/utils/file_size_formatter.dart';

class _History extends Fake implements HistoryFeatureState {
  @override
  final history = <TransferHistoryTableData>[].signal;
}

TransferHistoryTableData _row(String who, bool sent, int size) =>
    TransferHistoryTableData(
      id: '$who-$sent-$size',
      fileName: 'f.bin',
      fileSize: size,
      timestamp: DateTime(2026, 1, 1),
      isSender: sent,
      userOrDeviceName: who,
      status: 'completed',
    );

void main() {
  testWidgets('counts sent and received with one friend and sums size',
      (tester) async {
    final history = _History();
    history.history.value = [
      _row('Sanya Joshi', true, 1024),
      _row('Sanya Joshi', false, 2048),
      _row('Sanya Joshi', false, 1024),
      _row('Someone Else', true, 999999),
    ];
    final friend = Friend(
      id: 's',
      userId: 'me',
      friendUserId: 'uid-s',
      friendEmail: 'sanya@zap.app',
      friendDisplayName: 'Sanya Joshi',
      addedAt: DateTime(2026, 1, 1),
    );
    await tester.pumpWidget(ProviderScope(
      overrides: [historyStateProvider.overrideWithValue(history)],
      child: MaterialApp(
          home: Scaffold(body: FriendDetailStats(friend: friend))),
    ));
    expect(find.text('1'), findsOneWidget); // sent
    expect(find.text('2'), findsOneWidget); // received
    expect(find.text(FileSizeFormatter.format(4096)), findsOneWidget); // shared with this friend
  });
}
