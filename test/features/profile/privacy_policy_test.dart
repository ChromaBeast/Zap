import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_storage/get_storage.dart';
import 'package:mockito/mockito.dart';
import 'package:zap/core/widgets/app_markdown_parser.dart';
import 'package:zap/core/widgets/app_markdown_view.dart';
import 'package:zap/features/profile/screens/privacy_policy_screen.dart';
import 'package:zap/features/profile/services/privacy_policy_fallback.dart';
import 'package:zap/features/profile/services/privacy_policy_repository.dart';

import '../../shared/get_storage_test_support.dart';

class _MockHttpClient extends Mock implements HttpClient {
  @override
  Duration? connectionTimeout;

  @override
  Future<HttpClientRequest> getUrl(Uri url) {
    return Future.error(const SocketException('offline in test'));
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late GetStorage storage;

  setUp(() async {
    storage = await initTestStorage('privacy_policy_test');
  });

  group('AppMarkdownParser', () {
    test('parses various markdown block types correctly', () {
      const sample = '''
# Main Header
## Sub Header
### Section
---
* Bullet point
> Quote text
| Header 1 | Header 2 |
| Value 1  | Value 2  |
Regular paragraph text with **bold** and *italic*.
''';

      final blocks = AppMarkdownParser.parse(sample);
      expect(blocks, isNotEmpty);
      expect(blocks.any((b) => b.type == MarkdownBlockType.h1), isTrue);
      expect(blocks.any((b) => b.type == MarkdownBlockType.h2), isTrue);
      expect(blocks.any((b) => b.type == MarkdownBlockType.h3), isTrue);
      expect(blocks.any((b) => b.type == MarkdownBlockType.divider), isTrue);
      expect(blocks.any((b) => b.type == MarkdownBlockType.bullet), isTrue);
      expect(blocks.any((b) => b.type == MarkdownBlockType.quote), isTrue);
      expect(blocks.any((b) => b.type == MarkdownBlockType.table), isTrue);
      expect(blocks.any((b) => b.type == MarkdownBlockType.paragraph), isTrue);
    });
  });

  group('PrivacyPolicyRepository', () {
    test('returns bundled markdown when cache is empty', () {
      final repo = PrivacyPolicyRepository(
        storage: storage,
        clientFactory: _MockHttpClient.new,
      );
      final md = repo.getLocalMarkdown();
      expect(md, contains('Zap Privacy Policy'));
      expect(md, contains('account-backed signaling'));
      expect(md, equals(PrivacyPolicyFallback.markdown));
    });

    test('returns cached markdown when available', () async {
      await storage.write(PrivacyPolicyRepository.cacheKey, '# Custom Policy');
      final repo = PrivacyPolicyRepository(
        storage: storage,
        clientFactory: _MockHttpClient.new,
      );
      final md = repo.getLocalMarkdown();
      expect(md, equals('# Custom Policy'));
    });
  });

  group('PrivacyPolicyScreen', () {
    testWidgets('renders markdown view and contact info', (tester) async {
      await storage.write(
          PrivacyPolicyRepository.cacheKey, '# Short Policy\n\nBrief content.');
      final repo = PrivacyPolicyRepository(
        storage: storage,
        clientFactory: _MockHttpClient.new,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: PrivacyPolicyScreen(repository: repo),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.byType(PrivacyPolicyScreen), findsOneWidget);
      expect(find.byType(AppMarkdownView), findsOneWidget);
      expect(find.text('Privacy policy'), findsOneWidget);
      expect(find.text('Questions or Data Requests?'), findsOneWidget);
      expect(find.text('Copy email'), findsOneWidget);
    });
  });
}
