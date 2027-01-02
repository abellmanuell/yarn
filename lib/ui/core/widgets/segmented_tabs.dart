import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/theme.dart';

typedef SegmentedTab<T> = ({T value, IconData icon, String label});

/// Tabs of equal width, with a white pill that slides to the chosen one.
class SegmentedTabs<T> extends StatelessWidget {
  const SegmentedTabs({
    super.key,
    required this.tabs,
    required this.selected,
    required this.onSelect,
  });

  final List<SegmentedTab<T>> tabs;
  final T selected;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final index = tabs.indexWhere((tab) => tab.value == selected);
    return Container(
      height: 50,
      padding: const .all(4),
      decoration: BoxDecoration(
        color: YarnColors.soft,
        borderRadius: .circular(25),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: quick,
            curve: Curves.easeOutCubic,
            alignment: Alignment(-1 + 2 * index / (tabs.length - 1), 0),
            child: FractionallySizedBox(
              widthFactor: 1 / tabs.length,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: .circular(21),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 8,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            crossAxisAlignment: .stretch,
            children: [for (final tab in tabs) Expanded(child: _tab(tab))],
          ),
        ],
      ),
    );
  }

  Widget _tab(SegmentedTab<T> tab) {
    final chosen = tab.value == selected;
    final color = chosen ? YarnColors.ink : YarnColors.muted;
    return Semantics(
      button: true,
      selected: chosen,
      child: GestureDetector(
        behavior: .opaque,
        onTap: () => onSelect(tab.value),
        child: Padding(
          padding: const .symmetric(horizontal: 12),
          child: FittedBox(
            fit: .scaleDown,
            child: Row(
              spacing: 7,
              children: [
                Icon(tab.icon, size: 19, color: color),
                Text(
                  tab.label,
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: .w600,
                    color: color,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
