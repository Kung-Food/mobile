import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_tap.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Underlined words that a tap follows.
class AppLink extends StatelessWidget {
  const AppLink({required this.label, required this.onTap, super.key});

  final String label;

  /// The work of a tap.
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) => AppTap(
    onTap: onTap,
    builder: (context, run, {required isSpinning}) {
      final ink = AppLook.readColors(context).link;
      return Semantics(
        container: true,
        link: true,
        label: label,
        onTap: run,
        excludeSemantics: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: run,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                widthFactor: 1,
                heightFactor: 1,
                child: Text(
                  label,
                  style: AppText.read(context).strongBody.copyWith(
                    color: ink,
                    decoration: TextDecoration.underline,
                    decorationColor: ink,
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
