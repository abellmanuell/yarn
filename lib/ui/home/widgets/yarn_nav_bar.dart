import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/theme.dart';

/// Floating navigation pill with a separate create button. Video and
/// Add friend don't exist yet, so they do nothing.
class YarnNavBar extends StatelessWidget {
  const YarnNavBar({super.key, required this.onSearch, required this.onCreate});

  final VoidCallback onSearch;
  final VoidCallback onCreate;

  static const height = 64.0;

  static const _shadow = [
    BoxShadow(color: Color(0x1A0B3B32), blurRadius: 24, offset: Offset(0, 8)),
  ];

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Row(
        crossAxisAlignment: .stretch,
        children: [
          Expanded(
            child: DecoratedBox(
              decoration: const ShapeDecoration(
                color: Colors.white,
                shape: StadiumBorder(),
                shadows: _shadow,
              ),
              child: Material(
                type: .transparency,
                child: Row(
                  mainAxisAlignment: .spaceEvenly,
                  children: [
                    _item(Icons.home_rounded, 'Home', selected: true),
                    _item(CupertinoIcons.search, 'Search', onPressed: onSearch),
                    _item(CupertinoIcons.videocam, 'Video'),
                    _item(CupertinoIcons.person_add, 'Add friend'),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          DecoratedBox(
            decoration: const BoxDecoration(shape: .circle, boxShadow: _shadow),
            child: IconButton.filled(
              tooltip: 'Create post',
              onPressed: onCreate,
              style: IconButton.styleFrom(
                fixedSize: const Size.square(height),
                backgroundColor: YarnColors.accent,
                foregroundColor: YarnColors.onAccent,
              ),
              icon: const Icon(CupertinoIcons.add, size: 26),
            ),
          ),
        ],
      ),
    );
  }

  Widget _item(
    IconData icon,
    String label, {
    bool selected = false,
    VoidCallback? onPressed,
  }) {
    return Semantics(
      selected: selected,
      child: Stack(
        alignment: .center,
        children: [
          IconButton(
            tooltip: label,
            onPressed: onPressed ?? () {},
            icon: Icon(
              icon,
              size: 25,
              color: selected ? YarnColors.ink : YarnColors.muted,
            ),
          ),
          if (selected)
            const Positioned(
              bottom: 3,
              child: CircleAvatar(
                radius: 2,
                backgroundColor: YarnColors.accent,
              ),
            ),
        ],
      ),
    );
  }
}
