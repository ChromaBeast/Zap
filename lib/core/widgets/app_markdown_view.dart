import 'package:material_ui/material_ui.dart';
import 'package:zap/core/theme/app_tokens.dart';
import 'package:zap/core/widgets/app_glass_card.dart';
import 'package:zap/core/widgets/app_markdown_parser.dart';

class AppMarkdownView extends StatelessWidget {
  final String markdown;

  const AppMarkdownView({super.key, required this.markdown});

  @override
  Widget build(BuildContext context) {
    final blocks = AppMarkdownParser.parse(markdown);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final block in blocks) ...[
          _buildBlock(context, block),
          const SizedBox(height: AppTokens.space12),
        ],
      ],
    );
  }

  Widget _buildBlock(BuildContext context, MarkdownBlock block) {
    final textStyle = AppTokens.body.copyWith(
      color: AppTokens.mutedTextFor(context).withValues(alpha: 0.85),
      height: 1.65,
    );

    switch (block.type) {
      case MarkdownBlockType.h1:
        return _MarkdownHeading(
          text: block.text,
          padding: const EdgeInsets.only(
            top: AppTokens.space12,
            bottom: AppTokens.space4,
          ),
          style: AppTokens.titleLg.copyWith(fontWeight: FontWeight.bold),
        );

      case MarkdownBlockType.h2:
        return _MarkdownH2(
          block: block,
        );

      case MarkdownBlockType.h3:
        return _MarkdownHeading(
          text: block.text,
          padding: const EdgeInsets.only(
            top: AppTokens.space8,
            bottom: AppTokens.space2,
          ),
          style: AppTokens.bodyLg.copyWith(fontWeight: FontWeight.w600),
        );

      case MarkdownBlockType.divider:
        return Divider(
          color: AppTokens.borderFor(context).withValues(alpha: 0.2),
          height: AppTokens.space24,
        );

      case MarkdownBlockType.bullet:
        return _MarkdownBullet(
          block: block,
          textStyle: textStyle,
        );

      case MarkdownBlockType.quote:
        return AppGlassCard(
          padding: const EdgeInsets.all(AppTokens.space12),
          child: RichText(
            text: TextSpan(
              style: textStyle.copyWith(fontStyle: FontStyle.italic),
              children: AppMarkdownParser.parseInlineSpans(
                block.text,
                context,
              ),
            ),
          ),
        );

      case MarkdownBlockType.table:
        return _buildTableCard(context, block.tableRows);

      case MarkdownBlockType.paragraph:
        return RichText(
          text: TextSpan(
            style: textStyle,
            children: AppMarkdownParser.parseInlineSpans(
              block.text,
              context,
            ),
          ),
        );
    }
  }

  Widget _buildTableCard(BuildContext context, List<List<String>> rows) {
    if (rows.isEmpty) return const SizedBox.shrink();

    final isDark = Theme.of(context).brightness == Brightness.dark;
    return AppGlassCard(
      opacity: isDark ? 0.4 : 0.6,
      padding: const EdgeInsets.all(AppTokens.space12),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppTokens.space4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var j = 0; j < rows[i].length; j++)
                    Expanded(
                      flex: j == 0 ? 2 : 3,
                      child: Text(
                        rows[i][j],
                        style: (i == 0 ? AppTokens.label : AppTokens.bodyMd)
                            .copyWith(
                          color: i == 0
                              ? AppTokens.textFor(context)
                              : AppTokens.mutedTextFor(context)
                                  .withValues(alpha: 0.85),
                          fontWeight:
                              i == 0 ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (i < rows.length - 1)
              Divider(
                color: AppTokens.borderFor(context).withValues(alpha: 0.15),
                height: 1,
              ),
          ],
        ],
      ),
    );
  }
}

class _MarkdownH2 extends StatelessWidget {
  const _MarkdownH2({
    required this.block,
  });

  final MarkdownBlock block;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        top: AppTokens.space16,
        bottom: AppTokens.space4,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 3,
            height: 22,
            margin: const EdgeInsets.only(
              top: 3,
              right: AppTokens.space12,
            ),
            decoration: BoxDecoration(
              color: AppTokens.brandFor(context).withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(AppTokens.rFull),
            ),
          ),
          Expanded(
            child: Text(
              block.text,
              style: AppTokens.titleMd.copyWith(
                color: AppTokens.textFor(context),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MarkdownBullet extends StatelessWidget {
  const _MarkdownBullet({
    required this.block,
    required this.textStyle,
  });

  final MarkdownBlock block;
  final TextStyle textStyle;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: AppTokens.space8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 5,
            height: 5,
            margin: const EdgeInsets.only(
              top: 8,
              right: AppTokens.space12,
            ),
            decoration: BoxDecoration(
              color: AppTokens.brandFor(context).withValues(alpha: 0.8),
              shape: BoxShape.circle,
            ),
          ),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: textStyle,
                children: AppMarkdownParser.parseInlineSpans(
                  block.text,
                  context,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A heading line in the app's text colour.
class _MarkdownHeading extends StatelessWidget {
  const _MarkdownHeading({
    required this.text,
    required this.padding,
    required this.style,
  });

  final String text;
  final EdgeInsetsGeometry padding;
  final TextStyle style;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Text(
        text,
        style: style.copyWith(color: AppTokens.textFor(context)),
      ),
    );
  }
}
