import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/history/widgets/history_timeline_sections.dart';
import 'package:zap/shared/database/database.dart';

void main() {
  TransferHistoryTableData at(String id, DateTime timestamp) {
    return TransferHistoryTableData(
      id: id,
      fileName: '$id.txt',
      fileSize: 1,
      userOrDeviceName: 'Peer',
      isSender: true,
      timestamp: timestamp,
      status: 'completed',
    );
  }

  test('groups today, yesterday, then one section per month', () {
    final now = DateTime(2026, 11, 25, 15);
    final sections = groupHistoryIntoSections(
      [
        at('october', DateTime(2026, 10, 3)),
        at('today', DateTime(2026, 11, 25, 9)),
        at('earlier-nov', DateTime(2026, 11, 10)),
        at('yesterday', DateTime(2026, 11, 24, 23)),
        at('last-year', DateTime(2025, 12, 31)),
        at('today-2', DateTime(2026, 11, 25, 8)),
      ],
      now: now,
      locale: 'en',
    );

    expect(sections.map((s) => s.label), [
      'Today',
      'Yesterday',
      'November 2026',
      'October 2026',
      'December 2025',
    ]);
    expect(sections.first.items.map((e) => e.id), ['today', 'today-2']);
  });

  test('yesterday crosses month boundaries', () {
    final sections = groupHistoryIntoSections(
      [at('y', DateTime(2026, 11, 30, 22))],
      now: DateTime(2026, 12, 1, 8),
      locale: 'en',
    );

    expect(sections.single.label, 'Yesterday');
  });

  test('a language without loaded date symbols falls back to English', () {
    final sections = groupHistoryIntoSections(
      [at('old', DateTime(2026, 3, 2))],
      now: DateTime(2026, 11, 25),
      locale: 'hi',
    );

    expect(sections.single.label, 'March 2026');
  });
}
