import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/ui/app_avatar_button.dart';
import 'package:kung_food/ui/app_icon_button.dart';

import 'signed_in_app.dart';
import 'test_phone.dart';
import 'walk_app.dart';

/// Makes a phone with a signed-out account, one whose server needs an update
/// and has a suspended household, and the kitchen of the second open.
Future<TestPhone> _createTroubledPhone() async {
  final phone = await createSignedInPhone();
  final cabin = phone.network.findServer('cabin.example.com')
    ..households = {
      'shed': ('Shed by the long lake', false),
      'boat': ('Boathouse', true),
    };
  await signInBefore(phone, 'cabin.example.com');
  phone.home.endSignIns();
  cabin
    ..apiLevel = 2
    ..oldestAppLevel = 2;
  return phone;
}

/// Shows Connect, Connect with an error, Tonight with what is said above the
/// tab bar, Kitchens, Add a server and the sheet of signing out, and calls
/// [look] at each place.
Future<void> lookThroughAccounts(
  WidgetTester tester,
  Size screen,
  Future<void> Function(String where) look,
) async {
  final unread = TestPhone();
  unread.files.failsReads = true;
  final report = FlutterError.onError;
  FlutterError.onError = (_) {};
  await startApp(tester, screen, phone: unread);
  FlutterError.onError = report;
  await look('a list that cannot be read');

  await tester.pumpWidget(const SizedBox());
  await startApp(tester, screen, phone: TestPhone());
  await look('Connect');
  await tester.enterText(find.byType(EditableText), 'http://example.com');
  await tapSettled(tester, find.text('Continue'));
  await look('Connect with an error');

  await tester.pumpWidget(const SizedBox());
  await startApp(tester, screen, phone: await _createTroubledPhone());
  await look('Tonight with notices');
  await tapSettled(tester, find.byType(AppAvatarButton));
  await lookDownPage(tester, () => look('Kitchens'));
  await tapSettled(tester, find.text('Add a server'));
  await look('Add a server');
  await tapSettled(tester, find.byType(AppIconButton).first);
  await tapSettled(tester, find.text('Sign out').first);
  await look('the sheet of signing out');
}
