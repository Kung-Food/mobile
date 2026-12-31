import 'package:kung_food/ui/app_button_variant.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_tap.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// A button with words. It grows with them, and does the work of its tap once
/// at a time.
class AppButton extends StatelessWidget {
  const AppButton({
    required this.label,
    required this.onTap,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.fullWidth = false,
    super.key,
  });

  final String label;

  /// The work of a tap; null turns the button off.
  final Future<void> Function()? onTap;

  final AppButtonVariant variant;
  final AppIcon? icon;
  final bool fullWidth;

  @override
  Widget build(BuildContext context) => AppTap(
    onTap: onTap,
    builder: (context, run, {required isSpinning}) {
      final colors = AppLook.readColors(context);
      final (background, foreground, border) = switch (variant) {
        AppButtonVariant.primary => (colors.primary, colors.onPrimary, null),
        AppButtonVariant.secondary => (colors.surface, colors.ink, colors.edge),
        AppButtonVariant.quiet => (Colors.transparent, colors.ink, null),
        AppButtonVariant.danger => (colors.badBg, colors.badInk, null),
        AppButtonVariant.cook => (colors.cook, colors.onCook, null),
      };
      final button = FilledButton(
        onPressed: run,
        style: FilledButton.styleFrom(
          backgroundColor: background,
          foregroundColor: foreground,
          // Work that runs does not dim the button; only having none does.
          disabledBackgroundColor: background,
          disabledForegroundColor: foreground,
          side: border == null ? null : BorderSide(color: border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          minimumSize: const Size(48, 48),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          textStyle: AppText.read(context).strongBody,
          elevation: 0,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Opacity(
              opacity: isSpinning ? 0 : 1,
              alwaysIncludeSemantics: true,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (icon case final icon?) ...[
                    Icon(icon.data, size: 20),
                    const SizedBox(width: 8),
                  ],
                  Flexible(child: Text(label, textAlign: TextAlign.center)),
                ],
              ),
            ),
            if (isSpinning)
              SizedBox.square(
                dimension: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: foreground,
                ),
              ),
          ],
        ),
      );
      return Opacity(
        opacity: onTap == null ? 0.75 : 1,
        child: fullWidth
            ? SizedBox(width: double.infinity, child: button)
            : button,
      );
    },
  );
}
