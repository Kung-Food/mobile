import 'package:material_ui/material_ui.dart';

/// Makes what is given one button, which opens something.
class AppTappable extends StatelessWidget {
  const AppTappable({required this.onTap, required this.child, super.key});

  final VoidCallback onTap;
  final Widget child;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Semantics(
      button: true,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(onTap: onTap, child: child),
      ),
    ),
  );
}
