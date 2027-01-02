import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// The first letter of a person's name in a circle of their colour. A screen
/// reader is not told of it.
class AppPersonDot extends StatelessWidget {
  const AppPersonDot({required this.name, required this.tone, super.key});

  final String name;

  /// Which of the six colours of people, from 0.
  final int tone;

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.readColors(context);
    final colour = [
      colors.person1,
      colors.person2,
      colors.person3,
      colors.person4,
      colors.person5,
      colors.person6,
    ][tone];
    return ExcludeSemantics(
      child: DecoratedBox(
        decoration: BoxDecoration(color: colour, shape: BoxShape.circle),
        child: SizedBox.square(
          dimension: 24,
          child: Center(
            // The letter stays in its circle.
            child: MediaQuery.withNoTextScaling(
              child: Text(
                name.characters.take(1).toString().toUpperCase(),
                style: AppText(colors).strongBody.copyWith(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: colors.markInk,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
