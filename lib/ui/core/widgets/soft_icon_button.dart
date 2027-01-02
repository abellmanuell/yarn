import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/theme.dart';

/// A round, lightly filled button.
class SoftIconButton extends StatelessWidget {
  const SoftIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.iconSize = 21,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;
  final double iconSize;

  static const size = 44.0;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      style: IconButton.styleFrom(
        backgroundColor: YarnColors.soft,
        foregroundColor: YarnColors.ink,
        fixedSize: const Size.square(size),
        tapTargetSize: .shrinkWrap,
      ),
      icon: Icon(icon, size: iconSize),
    );
  }
}
