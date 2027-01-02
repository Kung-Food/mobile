import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_tap.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// A round-ended button that is chosen or not, or one that a tap takes away.
class AppChip extends StatelessWidget {
  const AppChip({
    required this.label,
    required this.onTap,
    this.count,
    this.leading,
    this.isChosen = false,
    this.isRemovable = false,
    super.key,
  });

  final String label;

  /// How many there are behind it, said after the label.
  final int? count;

  /// What stands before the label. A screen reader is not told of it.
  final Widget? leading;

  final bool isChosen;

  /// Draws a × and calls the chip by what the tap does.
  final bool isRemovable;

  /// The work of a tap; null turns the chip off.
  final Future<void> Function()? onTap;

  @override
  Widget build(BuildContext context) => AppTap(
    onTap: onTap,
    builder: (context, run, {required isSpinning}) {
      final colors = AppLook.readColors(context);
      final text = AppText.read(context);
      final isOff = onTap == null;
      final foreground = isChosen
          ? colors.onPrimary
          : isOff
          ? colors.muted
          : colors.ink;
      final shape = StadiumBorder(
        side: BorderSide(
          color: isChosen
              ? colors.primary
              : isOff
              ? colors.line
              : colors.edge,
        ),
      );
      final words = text.strongBody.copyWith(fontSize: 14, color: foreground);
      return Material(
        type: MaterialType.transparency,
        child: Semantics(
          container: true,
          button: true,
          enabled: !isOff,
          selected: isChosen && !isRemovable ? true : null,
          label: isRemovable
              ? 'Remove $label'
              : count == null
              ? label
              : '$label ($count)',
          onTap: run,
          excludeSemantics: true,
          // The chip is drawn lower than the 48 that a finger needs.
          child: InkWell(
            customBorder: const StadiumBorder(),
            onTap: run,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Ink(
                decoration: ShapeDecoration(
                  color: isChosen ? colors.primary : colors.surface,
                  shape: shape,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    minHeight: 44,
                    minWidth: 48,
                  ),
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      start: leading == null ? 14 : 9,
                      end: 14,
                      top: 4,
                      bottom: 4,
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (leading case final leading?) ...[
                          leading,
                          const SizedBox(width: 8),
                        ],
                        Flexible(child: Text(label, style: words)),
                        if (count case final count?) ...[
                          const SizedBox(width: 6),
                          Text(
                            '$count',
                            style: words.copyWith(fontWeight: FontWeight.w400),
                          ),
                        ],
                        if (isRemovable) ...[
                          const SizedBox(width: 6),
                          Icon(AppIcon.close.data, size: 16, color: foreground),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}
