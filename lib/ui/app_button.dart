import 'dart:math';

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
    this.trailingIcon,
    this.fullWidth = false,
    this.count = 0,
    this.readAs,
    super.key,
  });

  final String label;

  /// The work of a tap; null turns the button off.
  final Future<void> Function()? onTap;

  final AppButtonVariant variant;
  final AppIcon? icon;

  /// An icon after the words, such as the arrow of a button that opens choices.
  final AppIcon? trailingIcon;
  final bool fullWidth;

  /// A number shown in a circle after the label, when above 0.
  final int count;

  /// What a screen reader says in place of the words on the button.
  final String? readAs;

  /// Gives how wide a button with these words and an icon after them is.
  static double measureWidth(BuildContext context, String label) {
    final painter = TextPainter(
      text: TextSpan(text: label, style: AppText.read(context).strongBody),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final width = painter.width;
    painter.dispose();
    // The sides, the gap and the icon.
    return max(48, width.ceilToDouble() + 16 + 16 + 4 + 16);
  }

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
          padding: EdgeInsets.symmetric(
            // A number beside the words leaves its neighbours less room.
            horizontal: count > 0 ? 12 : 16,
            vertical: 10,
          ),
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
                  if (trailingIcon case final icon?) ...[
                    const SizedBox(width: 4),
                    Icon(icon.data, size: 16),
                  ],
                  if (count > 0) ...[
                    const SizedBox(width: 6),
                    DecoratedBox(
                      decoration: ShapeDecoration(
                        color: colors.primary,
                        shape: const StadiumBorder(),
                      ),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minWidth: 22),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 5),
                          child: Text(
                            '$count',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: colors.onPrimary),
                          ),
                        ),
                      ),
                    ),
                  ],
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
      final sized = Opacity(
        opacity: onTap == null ? 0.75 : 1,
        child: fullWidth
            ? SizedBox(width: double.infinity, child: button)
            : button,
      );
      return switch (readAs) {
        null => sized,
        final words => Semantics(
          container: true,
          button: true,
          enabled: run != null,
          label: words,
          onTap: run,
          excludeSemantics: true,
          child: sized,
        ),
      };
    },
  );
}
