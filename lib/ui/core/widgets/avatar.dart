import 'package:material_ui/material_ui.dart';

/// A round photo with an optional white ring.
class Avatar extends StatelessWidget {
  const Avatar(this.asset, {super.key, required this.size, this.ring = 0});

  final String asset;
  final double size;
  final double ring;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: .all(ring),
      decoration: const BoxDecoration(color: Colors.white, shape: .circle),
      child: ClipOval(
        child: Image.asset(asset, fit: .cover, excludeFromSemantics: true),
      ),
    );
  }
}
