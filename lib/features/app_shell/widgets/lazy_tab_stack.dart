import 'package:material_ui/material_ui.dart';

/// Builds each tab the first time it is shown, then keeps it alive so scroll
/// position, filters and drafts survive switching tabs. Hidden tabs have their
/// tickers muted and are excluded from focus and semantics.
class LazyTabStack extends StatefulWidget {
  const LazyTabStack({
    super.key,
    required this.index,
    required this.children,
  });

  final int index;
  final List<Widget> children;

  @override
  State<LazyTabStack> createState() => _LazyTabStackState();
}

class _LazyTabStackState extends State<LazyTabStack> {
  final Set<int> _visited = {};

  @override
  Widget build(BuildContext context) {
    _visited.add(widget.index);
    return IndexedStack(
      index: widget.index,
      sizing: StackFit.expand,
      children: [
        for (var i = 0; i < widget.children.length; i++)
          TickerMode(
            enabled: i == widget.index,
            child: ExcludeFocus(
              excluding: i != widget.index,
              child: _visited.contains(i)
                  ? widget.children[i]
                  : const SizedBox.shrink(),
            ),
          ),
      ],
    );
  }
}
