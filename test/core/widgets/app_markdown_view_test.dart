import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zap/core/widgets/app_markdown_parser.dart';
import 'package:zap/core/widgets/app_markdown_view.dart';

void main() {
  test('legal document tables discard separators and preserve following prose',
      () {
    final blocks = AppMarkdownParser.parse('''
| Setting | Meaning |
| --- | --- |
| Nearby | Local only |

After the table
***
___
* One item
''');
    expect(blocks.first.tableRows, [
      ['Setting', 'Meaning'],
      ['Nearby', 'Local only']
    ]);
    expect(blocks[1].text, 'After the table');
    expect(
        blocks.where((b) => b.type == MarkdownBlockType.divider), hasLength(2));
    expect(blocks.last.type, MarkdownBlockType.bullet);
  });

  for (final brightness in Brightness.values) {
    testWidgets('document structure and inline styles render in $brightness',
        (tester) async {
      await tester.pumpWidget(MaterialApp(
        theme: ThemeData(brightness: brightness),
        home: const Scaffold(
          body: SingleChildScrollView(child: AppMarkdownView(markdown: '''
# Privacy
## Transfers
### Local devices
---
- Keep **identity** safe
> Read *carefully*
Plain **bold** and *italic* then [help](https://example.com) end.
| Feature | Details |
| --- | --- |
| Encryption | Enabled |
''')),
        ),
      ));
      expect(find.text('Privacy'), findsOneWidget);
      expect(find.text('Transfers'), findsOneWidget);
      expect(find.text('Local devices'), findsOneWidget);
      expect(find.text('Feature'), findsOneWidget);
      expect(find.text('Encryption'), findsOneWidget);
      expect(
          find.text('Keep identity safe', findRichText: true), findsOneWidget);
      expect(find.text('Read carefully', findRichText: true), findsOneWidget);
      final paragraph = tester.widget<RichText>(find
          .text('Plain bold and italic then help end.', findRichText: true));
      final spans = (paragraph.text as TextSpan).children!.cast<TextSpan>();
      expect(spans.first.text, 'Plain ');
      expect(spans.firstWhere((s) => s.text == 'bold').style!.fontWeight,
          FontWeight.bold);
      expect(spans.firstWhere((s) => s.text == 'italic').style!.fontStyle,
          FontStyle.italic);
      expect(spans.firstWhere((s) => s.text == 'help').recognizer, isNotNull);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('empty markdown occupies no text content', (tester) async {
    await tester.pumpWidget(const MaterialApp(
        home: Scaffold(body: AppMarkdownView(markdown: ' \n\n '))));
    expect(find.byType(RichText), findsNothing);
  });
}
