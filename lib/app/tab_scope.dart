import 'package:flutter/widgets.dart';

/// Lets the pages of a tab ask whether theirs is the one on the screen.
class TabScope extends InheritedWidget {
  const TabScope({required this.isShown, required super.child, super.key});

  /// Tells whether the tab is selected with nothing over the shell.
  final bool Function() isShown;

  @override
  bool updateShouldNotify(TabScope oldWidget) => false;
}
