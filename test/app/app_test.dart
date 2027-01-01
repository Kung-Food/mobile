import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_sheet.dart';
import 'package:kung_food/ui/generated/app_colors.dart';

import '../support/signed_in_app.dart';
import '../support/test_phone.dart';

void main() {
  testWidgets('the app starts on Tonight, with its five tabs in order', (
    tester,
  ) async {
    await pumpPhone(tester, await createSignedInPhone());

    expect(find.text('This screen is not built yet.'), findsOneWidget);
    const tabs = ['Tonight', 'Recipes', 'Plan', 'Pantry', 'Shopping'];
    final places = [
      for (final tab in tabs) tester.getCenter(find.text(tab).last).dx,
    ];
    expect(places, orderedEquals([...places]..sort()));
    expect(find.text('Tonight'), findsNWidgets(2));
  });

  testWidgets('in dark the status bar has light icons', (tester) async {
    // What an earlier test left is replaced first.
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.dark);
    await tester.pump();
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    await pumpPhone(tester, await createSignedInPhone());

    expect(SystemChrome.latestStyle?.statusBarIconBrightness, Brightness.light);
  });

  testWidgets("Android's buttons are light on the green bar and dark on a "
      'white sheet', (tester) async {
    await pumpPhone(tester, await createSignedInPhone());
    final onBar = SystemChrome.latestStyle!;
    expect(onBar.systemNavigationBarIconBrightness, Brightness.light);
    expect(onBar.systemNavigationBarColor!.a, 0);

    openAppSheet(
      tester.element(find.text('This screen is not built yet.')),
      title: 'Plain yogurt',
      builder: (_) => const SizedBox(height: 100),
    );
    await tester.pumpAndSettle();

    expect(
      SystemChrome.latestStyle!.systemNavigationBarIconBrightness,
      Brightness.dark,
    );
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets("Android's buttons are dark on a light page without tabs", (
    tester,
  ) async {
    // What an earlier test left is replaced first.
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle.light);
    await tester.pump();

    await pumpPhone(tester, TestPhone());

    final style = SystemChrome.latestStyle!;
    expect(style.systemNavigationBarIconBrightness, Brightness.dark);
    expect(style.systemNavigationBarColor!.a, 0);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets('the app follows the phone to dark, in the dark colours', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    await pumpPhone(tester, await createSignedInPhone());
    AppColors readShown() => AppLook.readColors(
      tester.element(find.text('This screen is not built yet.')),
    );
    expect(readShown().ground, AppColors.light.ground);

    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();

    expect(readShown().ground, AppColors.dark.ground);
    expect(readShown().bar, AppColors.dark.bar);
  });
}
