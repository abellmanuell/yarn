import 'package:material_ui/material_ui.dart';
import 'package:yarn/ui/core/theme.dart';

/// The look shared by every form field.
InputDecoration appFieldDecoration(String label, {String? helper}) =>
    InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: YarnColors.muted),
      helperText: helper,
      helperMaxLines: 2,
      errorMaxLines: 2,
      alignLabelWithHint: true,
      filled: true,
      fillColor: YarnColors.soft,
      contentPadding: const .symmetric(horizontal: 16, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: .circular(16),
        borderSide: .none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: .circular(16),
        borderSide: const BorderSide(color: YarnColors.accent, width: 1.5),
      ),
    );

/// A wide button that shows when it's busy.
class SubmitButton extends StatelessWidget {
  const SubmitButton({
    super.key,
    required this.label,
    required this.busy,
    required this.onPressed,
  });

  final String label;
  final bool busy;

  /// Null disables the button.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: busy ? null : onPressed,
      style: FilledButton.styleFrom(
        minimumSize: const Size.fromHeight(52),
        textStyle: const TextStyle(
          fontFamily: 'Figtree',
          fontSize: 17,
          fontWeight: .w600,
        ),
      ),
      child: busy
          ? SizedBox.square(
              dimension: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                semanticsLabel: label,
              ),
            )
          : Text(label),
    );
  }
}
