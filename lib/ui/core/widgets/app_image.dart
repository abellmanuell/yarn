import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:yarn/ui/core/theme.dart';

/// Whether an image or video is on the web rather than bundled with the app.
bool isRemote(String source) => source.startsWith(RegExp('https?://'));

/// A photo from a URL or asset path, filling its space.
class AppImage extends StatelessWidget {
  const AppImage(this.source, {super.key, this.semanticLabel, this.fallback});

  final String source;
  final String? semanticLabel;

  /// Shown if the photo can't be loaded.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    if (!isRemote(source)) {
      return Image.asset(
        source,
        fit: .cover,
        semanticLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
      );
    }
    // No sharper than the screen can show, to save memory.
    final width =
        MediaQuery.sizeOf(context).shortestSide *
        MediaQuery.devicePixelRatioOf(context);
    return Image(
      image: ResizeImage(
        NetworkImage(source),
        width: width.ceil(),
        policy: .fit,
      ),
      fit: .cover,
      semanticLabel: semanticLabel,
      excludeFromSemantics: semanticLabel == null,
      frameBuilder: (_, child, frame, _) => ColoredBox(
        color: YarnColors.soft,
        child: SizedBox.expand(
          child: AnimatedOpacity(
            duration: quick,
            opacity: frame == null ? 0 : 1,
            child: child,
          ),
        ),
      ),
      errorBuilder: (_, _, _) =>
          fallback ??
          const ColoredBox(
            color: YarnColors.soft,
            child: Center(
              child: Icon(CupertinoIcons.photo, color: YarnColors.muted),
            ),
          ),
    );
  }
}
