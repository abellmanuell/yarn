import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/app_image.dart';

/// A round photo with an optional white ring.
class Avatar extends StatelessWidget {
  const Avatar(this.source, {super.key, required this.size, this.ring = 0});

  /// Shows a placeholder when null.
  final String? source;
  final double size;
  final double ring;

  @override
  Widget build(BuildContext context) {
    final source = this.source;
    return Container(
      width: size,
      height: size,
      padding: .all(ring),
      decoration: const BoxDecoration(color: Colors.white, shape: .circle),
      child: ClipOval(
        child: source != null
            ? AppImage(source)
            : ColoredBox(
                color: YarnColors.brandTint,
                child: Icon(
                  CupertinoIcons.person_fill,
                  size: size * 0.55,
                  color: YarnColors.accent,
                ),
              ),
      ),
    );
  }
}
