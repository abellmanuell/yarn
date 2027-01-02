import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/theme.dart';
import 'package:yarn/ui/core/widgets/soft_icon_button.dart';

/// A white page with a back button, no wider than is comfortable to read.
/// [child] goes to the bottom edge, so it has to keep clear of the home bar.
class PageFrame extends StatelessWidget {
  const PageFrame({
    super.key,
    required this.title,
    this.trailing,
    this.wideTitle = false,
    required this.child,
  });

  final Widget title;

  /// Whether [title] goes all the way to the right, rather than being centred.
  final bool wideTitle;

  /// At most as wide as the back button, or the title is off centre.
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: .dark,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: Column(
                children: [
                  Padding(
                    padding: const .fromLTRB(pageMargin, 8, pageMargin, 8),
                    child: Row(
                      spacing: 10,
                      children: [
                        SoftIconButton(
                          icon: CupertinoIcons.chevron_back,
                          tooltip: 'Back',
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                        Expanded(
                          child: DefaultTextStyle.merge(
                            textAlign: .center,
                            maxLines: 1,
                            overflow: .ellipsis,
                            style: const TextStyle(
                              fontSize: 17.5,
                              fontWeight: .w600,
                            ),
                            child: title,
                          ),
                        ),
                        if (!wideTitle)
                          trailing ??
                              const SizedBox(width: SoftIconButton.size),
                      ],
                    ),
                  ),
                  Expanded(child: child),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
