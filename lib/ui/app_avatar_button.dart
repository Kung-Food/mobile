import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// A round button with the first letter of a name, which opens a page.
class AppAvatarButton extends StatelessWidget {
  const AppAvatarButton({
    required this.name,
    required this.label,
    required this.onOpen,
    super.key,
  });

  /// Whose first letter is shown.
  final String name;

  /// What a screen reader calls the button.
  final String label;

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.readColors(context);
    return MergeSemantics(
      child: Semantics(
        label: label,
        button: true,
        child: Material(
          color: colors.primary,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onOpen,
            child: SizedBox.square(
              dimension: 48,
              child: Center(
                // The letter stays in its circle.
                child: ExcludeSemantics(
                  child: MediaQuery.withNoTextScaling(
                    child: Text(
                      name.characters.take(1).toString().toUpperCase(),
                      style: AppText(colors).strongBody
                          .copyWith(fontSize: 20, color: colors.onPrimary),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
