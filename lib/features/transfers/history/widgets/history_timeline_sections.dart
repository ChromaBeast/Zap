import 'package:intl/intl.dart';
import 'package:zap/l10n/app_copy.dart';
import 'package:zap/shared/database/database.dart';

/// One date section of the History timeline: today, yesterday, then one
/// section per calendar month ("November 2026").
class HistoryTimelineSection {
  HistoryTimelineSection(this.label, this._order);

  final String label;

  /// Larger sorts first: today, yesterday, then newer months.
  final int _order;
  final List<TransferHistoryTableData> items = [];
}

/// Groups [history] into date sections (newest section first); entries keep
/// their order within a section.
List<HistoryTimelineSection> groupHistoryIntoSections(
  List<TransferHistoryTableData> history, {
  DateTime? now,
  String? locale,
}) {
  final clock = now ?? DateTime.now();
  final today = DateTime(clock.year, clock.month, clock.day);
  final yesterday = DateTime(clock.year, clock.month, clock.day - 1);
  final monthFormat = DateFormat.yMMMM(_dateLocale(locale ?? AppCopy.language));
  final sections = <int, HistoryTimelineSection>{};

  for (final item in history) {
    final date = item.timestamp;
    final day = DateTime(date.year, date.month, date.day);
    final int order;
    final String Function() label;
    if (day == today) {
      order = _todayOrder;
      label = () => AppCopy.text('uie7c0775e');
    } else if (day == yesterday) {
      order = _todayOrder - 1;
      label = () => AppCopy.text('ui93ae68c7');
    } else {
      order = date.year * 12 + date.month - 1;
      label = () => monthFormat.format(DateTime(date.year, date.month));
    }
    sections
        .putIfAbsent(order, () => HistoryTimelineSection(label(), order))
        .items
        .add(item);
  }
  return sections.values.toList(growable: false)
    ..sort((a, b) => b._order.compareTo(a._order));
}

/// Above any month index, so today/yesterday always lead.
const int _todayOrder = 1 << 40;

/// English uses intl's built-in default locale. Other languages need date
/// symbols (loaded by the Material localizations delegate); until they are,
/// month names fall back to English instead of throwing.
String? _dateLocale(String language) {
  if (language.isEmpty || language == 'en') return null;
  try {
    return DateFormat.localeExists(language) ? language : null;
  } on Exception {
    return null;
  }
}
