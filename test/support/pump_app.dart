import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_toasts.dart';
import 'package:kung_food/ui/app_toasts_host.dart';
import 'package:kung_food/ui/generated/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// Pumps a widget on a page of an app that has the look and the toasts.
Future<void> pumpInApp(WidgetTester tester, Widget child) => tester.pumpWidget(
  MaterialApp(
    theme: AppLook.buildTheme(AppColors.light, Brightness.light),
    darkTheme: AppLook.buildTheme(AppColors.dark, Brightness.dark),
    builder: (context, child) => AppToastsHost(child: child!),
    home: Scaffold(body: child),
  ),
);

/// Reads the toasts of the app that was pumped.
AppToasts readToasts(WidgetTester tester) =>
    AppToasts.of(tester.element(find.byType(Scaffold).first));
