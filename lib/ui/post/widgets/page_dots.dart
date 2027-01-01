import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/theme.dart';

/// A dot for each page, with the current one stretched.
class PageDots extends StatelessWidget {
  const PageDots({super.key, required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: .center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: i == current ? 18 : 6,
            height: 6,
            margin: const .symmetric(horizontal: 3),
            decoration: BoxDecoration(
              color: i == current ? YarnColors.accent : YarnColors.divider,
              borderRadius: .circular(3),
            ),
          ),
      ],
    );
  }
}
