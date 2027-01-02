import 'package:flutter/services.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:material_ui/material_ui.dart';

/// The ground of a page, inside the phone's safe area, with system bars that
/// can be read over it.
class AppPageFrame extends StatelessWidget {
  const AppPageFrame({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      // The tab bar and sheets lie lower, so theirs still win at the bottom.
      value: AppLook.styleBottom(brightness).copyWith(
        statusBarColor: Colors.transparent,
        statusBarBrightness: brightness,
        statusBarIconBrightness: brightness == Brightness.dark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: AppLook.readColors(context).ground,
        body: SafeArea(child: child),
      ),
    );
  }
}
