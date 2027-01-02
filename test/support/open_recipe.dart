import 'package:flutter_test/flutter_test.dart';

import 'signed_in_app.dart';
import 'test_phone.dart';
import 'walk_app.dart';

/// Starts the app and opens the recipe of this title from the list.
Future<void> openRecipePage(
  WidgetTester tester,
  TestPhone phone,
  String title,
) async {
  await pumpPhone(tester, phone);
  await tapSettled(tester, findTab('Recipes'));
  await tapSettled(tester, find.text(title));
}

/// Goes back from the page on top.
Future<void> leavePage(WidgetTester tester) =>
    tapSettled(tester, find.bySemanticsLabel('Back').last);

/// Chooses a scale in the sheet of the page on top.
Future<void> chooseRecipeScale(WidgetTester tester, String scale) async {
  await tapSettled(tester, find.bySemanticsLabel('More ways to scale').last);
  await tapSettled(tester, find.text(scale).last);
}

/// Chooses units in the sheet of the page on top.
Future<void> chooseRecipeUnits(WidgetTester tester, String units) async {
  await tapSettled(tester, find.bySemanticsLabel(RegExp('^Units, ')).last);
  await tapSettled(tester, find.text(units).last);
}
