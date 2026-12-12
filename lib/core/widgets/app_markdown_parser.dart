import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:zap/core/theme/app_tokens.dart';

enum MarkdownBlockType { h1, h2, h3, divider, bullet, quote, table, paragraph }

class MarkdownBlock {
  final MarkdownBlockType type;
  final String text;
  final List<List<String>> tableRows;

  const MarkdownBlock({
    required this.type,
    this.text = '',
    this.tableRows = const [],
  });
}

class AppMarkdownParser {
  AppMarkdownParser._();

  static List<MarkdownBlock> parse(String markdown) {
    final blocks = <MarkdownBlock>[];
    final lines = markdown.split('\n');
    var i = 0;

    while (i < lines.length) {
      final rawLine = lines[i];
      final line = rawLine.trim();

      if (line.isEmpty) {
        i++;
        continue;
      }

      if (line.startsWith('# ')) {
        blocks.add(
            MarkdownBlock(type: MarkdownBlockType.h1, text: line.substring(2)));
        i++;
      } else if (line.startsWith('## ')) {
        blocks.add(
            MarkdownBlock(type: MarkdownBlockType.h2, text: line.substring(3)));
        i++;
      } else if (line.startsWith('### ')) {
        blocks.add(
            MarkdownBlock(type: MarkdownBlockType.h3, text: line.substring(4)));
        i++;
      } else if (line == '---' || line == '***' || line == '___') {
        blocks.add(const MarkdownBlock(type: MarkdownBlockType.divider));
        i++;
      } else if (line.startsWith('* ') || line.startsWith('- ')) {
        blocks.add(MarkdownBlock(
            type: MarkdownBlockType.bullet, text: line.substring(2)));
        i++;
      } else if (line.startsWith('> ')) {
        blocks.add(MarkdownBlock(
            type: MarkdownBlockType.quote, text: line.substring(2)));
        i++;
      } else if (line.startsWith('|') && line.endsWith('|')) {
        final tableLines = <List<String>>[];
        while (i < lines.length && lines[i].trim().startsWith('|')) {
          final rowLine = lines[i].trim();
          if (!rowLine.contains('---')) {
            final cells = rowLine
                .split('|')
                .where((c) => c.isNotEmpty)
                .map((c) => c.trim())
                .toList();
            if (cells.isNotEmpty) tableLines.add(cells);
          }
          i++;
        }
        blocks.add(MarkdownBlock(
            type: MarkdownBlockType.table, tableRows: tableLines));
      } else {
        blocks
            .add(MarkdownBlock(type: MarkdownBlockType.paragraph, text: line));
        i++;
      }
    }
    return blocks;
  }

  static List<InlineSpan> parseInlineSpans(String text, BuildContext context) {
    final spans = <InlineSpan>[];
    final regex = RegExp(r'(\*\*(.*?)\*\*|\*(.*?)\*|\[(.*?)\]\((.*?)\))');
    var lastIndex = 0;

    for (final match in regex.allMatches(text)) {
      if (match.start > lastIndex) {
        spans.add(TextSpan(text: text.substring(lastIndex, match.start)));
      }

      final fullMatch = match.group(0)!;
      if (fullMatch.startsWith('**') && fullMatch.endsWith('**')) {
        spans.add(TextSpan(
          text: match.group(2),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ));
      } else if (fullMatch.startsWith('*') && fullMatch.endsWith('*')) {
        spans.add(TextSpan(
          text: match.group(3),
          style: const TextStyle(fontStyle: FontStyle.italic),
        ));
      } else if (fullMatch.startsWith('[') && fullMatch.contains('](')) {
        final label = match.group(4) ?? '';
        final url = match.group(5) ?? '';
        spans.add(TextSpan(
          text: label,
          style: TextStyle(
            // Main is only 3:1 on light surfaces; the tone helper gives the
            // text-safe shade there.
            color: AppTokens.signalToneFor(context, AppTokens.signalBlue),
            decoration: TextDecoration.underline,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () async {
              final uri = Uri.tryParse(url);
              if (uri != null) {
                await launchUrl(uri, mode: LaunchMode.externalApplication);
              }
            },
        ));
      }
      lastIndex = match.end;
    }

    if (lastIndex < text.length) {
      spans.add(TextSpan(text: text.substring(lastIndex)));
    }
    return spans;
  }
}
