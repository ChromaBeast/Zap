import 'package:flutter_test/flutter_test.dart';
import 'package:zap/features/transfers/history/models/history_category_match.dart';
import 'package:zap/features/transfers/history/models/history_filter_models.dart';

void main() {
  test('categories match by file extension, case-insensitively', () {
    expect(historyCategoryMatches('a.HEIC', HistoryCategory.images), isTrue);
    expect(historyCategoryMatches('a.mov', HistoryCategory.videos), isTrue);
    expect(historyCategoryMatches('a.m4a', HistoryCategory.audio), isTrue);
    expect(historyCategoryMatches('a.pdf', HistoryCategory.documents), isTrue);
    expect(historyCategoryMatches('a.zip', HistoryCategory.archives), isTrue);
  });

  test('a file only belongs to its own category', () {
    expect(historyCategoryMatches('a.mp4', HistoryCategory.images), isFalse);
    expect(historyCategoryMatches('noext', HistoryCategory.documents), isFalse);
  });

  test('all matches everything', () {
    expect(historyCategoryMatches('anything', HistoryCategory.all), isTrue);
  });
}
