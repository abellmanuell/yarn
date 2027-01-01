import 'package:material_ui/material_ui.dart';

/// Small text that stays readable on top of a photo or video.
class OverlayLabel extends StatelessWidget {
  const OverlayLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.black45,
        borderRadius: .circular(8),
      ),
      child: Padding(
        padding: const .symmetric(horizontal: 7, vertical: 3),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: .w500,
            color: Colors.white,
          ),
        ),
      ),
    );
  }
}
