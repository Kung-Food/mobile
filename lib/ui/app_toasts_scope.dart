import 'package:flutter/widgets.dart';
import 'package:kung_food/ui/app_toasts.dart';

/// Lets the widgets below find the messages of the app.
class AppToastsScope extends InheritedWidget {
  const AppToastsScope({required this.toasts, required super.child, super.key});

  final AppToasts toasts;

  @override
  bool updateShouldNotify(AppToastsScope oldWidget) =>
      toasts != oldWidget.toasts;
}
