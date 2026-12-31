import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_tap.dart';
import 'package:material_ui/material_ui.dart';

/// A button that is only an icon, with a name for a screen reader.
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.label,
    required this.onTap,
    super.key,
  });

  final AppIcon icon;
  final String label;

  /// The work of a tap; null turns the button off.
  final Future<void> Function()? onTap;

  @override
  Widget build(BuildContext context) => AppTap(
    onTap: onTap,
    builder: (context, run, {required isSpinning}) {
      final ink = AppLook.readColors(context).ink;
      return IconButton(
        onPressed: run,
        style: IconButton.styleFrom(
          foregroundColor: ink,
          disabledForegroundColor: onTap == null
              ? ink.withValues(alpha: 0.5)
              : ink,
          minimumSize: const Size.square(48),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        icon: isSpinning
            ? SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: ink,
                  semanticsLabel: label,
                ),
              )
            : Icon(icon.data, size: 24, semanticLabel: label),
      );
    },
  );
}
