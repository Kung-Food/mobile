import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/app/app.dart';
import 'package:kung_food/app/root_scope.dart';

import 'test_phone.dart';

/// Gives the app on a phone, as it starts.
Widget buildApp(TestPhone phone) =>
    createRootScope(overrides: phone.overrides, child: const KungFoodApp());

/// Makes a phone signed in to one server, with the one household "Flat".
Future<TestPhone> createSignedInPhone() async {
  final phone = TestPhone();
  await signInBefore(phone);
  return phone;
}

/// Signs in on a phone before the app is pumped.
Future<void> signInBefore(
  TestPhone phone, [
  String host = 'home.example.com',
]) async {
  final data = phone.startData();
  await phone.signIn(data, host);
  data.dispose();
}

/// Pumps the app on a screen of a phone's size.
Future<void> pumpPhone(WidgetTester tester, TestPhone phone) async {
  tester.view.physicalSize = const Size(400, 800);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(buildApp(phone));
  await tester.pumpAndSettle();
}
