import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/data/kitchens/kitchen_repository.dart';
import 'package:kung_food/data/kitchens/kitchen_store.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/ui/app_avatar_button.dart';
import 'package:kung_food/ui/app_icon_button.dart';
import 'package:kung_food/ui/app_tab_bar.dart';

import '../../support/signed_in_app.dart';
import '../../support/test_phone.dart';
import '../../support/walk_app.dart';

void main() {
  /// Signs in to the home server and then to the cabin's, whose kitchen is
  /// then open.
  Future<TestPhone> createPhoneWithTwoServers() async {
    final phone = await createSignedInPhone();
    phone.network.findServer('cabin.example.com')
      ..email = 'sam@cabin.example.com'
      ..households = {'shed': ('Shed', false)};
    await signInBefore(phone, 'cabin.example.com');
    return phone;
  }

  Future<void> openKitchensList(WidgetTester tester) =>
      tapSettled(tester, find.byType(AppAvatarButton));

  testWidgets('with two households the person chooses, and the choice is '
      'kept', (tester) async {
    final phone = TestPhone();
    phone.home.households = {'flat': ('Flat', false), 'shed': ('Shed', false)};
    await signInBefore(phone);
    await pumpPhone(tester, phone);
    expect(find.text('Kitchens'), findsOneWidget);
    expect(find.byType(AppTabBar), findsNothing);

    await tapSettled(tester, find.text('Shed'));
    expect(find.byType(AppTabBar), findsOneWidget);
    expect(find.text('Shed'), findsOneWidget);

    await tester.pumpWidget(const SizedBox());
    await pumpPhone(tester, phone);
    expect(find.text('Shed'), findsOneWidget);
    expect(find.byType(AppTabBar), findsOneWidget);
  });

  testWidgets('each account has its host and email, and its kitchens with a '
      'tick on the open one', (tester) async {
    final semantics = tester.ensureSemantics();
    final phone = await createPhoneWithTwoServers();
    phone.home.households = {
      'flat': ('Flat', false),
      'closed': ('Closed', true),
    };
    await pumpPhone(tester, phone);

    await openKitchensList(tester);

    for (final words in [
      'home.example.com',
      'sam@example.com',
      'cabin.example.com',
      'sam@cabin.example.com',
      'Flat',
      'Closed',
      'Suspended',
      'Add a server',
    ]) {
      expect(find.text(words), findsOneWidget, reason: words);
    }
    expect(find.text('Sign out'), findsNWidgets(2));
    expect(
      tester.getSemantics(find.text('Shed')),
      isSemantics(isSelected: true, isButton: true),
    );
    expect(
      tester.getSemantics(find.text('Flat')),
      isSemantics(isSelected: false),
    );
    expect(
      tester.getSemantics(find.text('Closed')),
      isSemantics(isButton: false),
    );
    semantics.dispose();
  });

  testWidgets('a switch shows the other kitchen, with the tabs made again on '
      'Tonight', (tester) async {
    await pumpPhone(tester, await createPhoneWithTwoServers());
    expect(find.text('Shed'), findsOneWidget);
    await openKitchensList(tester);
    await tapSettled(tester, find.text('Flat'));
    expect(find.text('Flat'), findsOneWidget);
    expect(find.text('Kitchens'), findsNothing);
    await tapSettled(tester, findTab('Plan'));

    // Switched from under the Plan tab, as no button of it does yet.
    final data = ProviderScope.containerOf(
      tester.element(find.byType(AppTabBar)),
    );
    final account =
        (await data.read(kitchenStoreProvider).readKitchens()).accounts.last;
    await data
        .read(kitchenRepositoryProvider)
        .openKitchen(
          Kitchen(
            server: account.server,
            accountId: account.id,
            householdId: account.households.single.id,
          ),
        );
    await tester.pumpAndSettle();

    expect(find.text('Shed'), findsOneWidget);
    expect(tester.widget<AppTabBar>(find.byType(AppTabBar)).current, 0);
  });

  testWidgets('a tap on the open kitchen goes back to it', (tester) async {
    await pumpPhone(tester, await createSignedInPhone());
    await openKitchensList(tester);

    await tapSettled(tester, find.text('Flat'));

    expect(find.text('Kitchens'), findsNothing);
  });

  testWidgets('another server is added from the list, and its kitchen '
      'shown', (tester) async {
    final phone = await createSignedInPhone();
    phone.network.findServer('cabin.example.com').households = {
      'shed': ('Shed', false),
    };
    await pumpPhone(tester, phone);
    await openKitchensList(tester);
    await tapSettled(tester, find.text('Add a server'));
    expect(find.text('Sign in to your Kung Food server.'), findsOneWidget);
    expect(find.text('Kung Food'), findsNothing);

    await tester.enterText(find.byType(EditableText), 'cabin.example.com');
    await tapSettled(tester, find.text('Continue'));

    expect(find.text('Shed'), findsOneWidget);
    expect(find.byType(AppTabBar), findsOneWidget);
    expect(find.text('Continue'), findsNothing);
  });

  testWidgets('signing in again from the list leaves Add a server', (
    tester,
  ) async {
    final phone = await createSignedInPhone();
    await pumpPhone(tester, phone);
    await openKitchensList(tester);
    await tapSettled(tester, find.text('Add a server'));

    await tester.enterText(find.byType(EditableText), 'home.example.com');
    await tapSettled(tester, find.text('Continue'));

    expect(find.text('Continue'), findsNothing);
    expect(find.text('Kitchens'), findsOneWidget);
    expect(find.text('home.example.com'), findsOneWidget);
  });

  /// Opens the sheet of the first account listed and signs out.
  Future<void> signOutOfFirst(WidgetTester tester) async {
    await tapSettled(tester, find.text('Sign out').first);
    expect(find.text('Sign out of home.example.com?'), findsOneWidget);
    expect(find.text('Its kitchens leave this phone.'), findsOneWidget);
    await tapSettled(tester, find.text('Sign out').last);
  }

  testWidgets('signing out of one server leaves the other as it was', (
    tester,
  ) async {
    await pumpPhone(tester, await createPhoneWithTwoServers());
    await openKitchensList(tester);

    await signOutOfFirst(tester);

    expect(find.text('Sign out of home.example.com?'), findsNothing);
    expect(find.text('home.example.com'), findsNothing);
    expect(find.text('cabin.example.com'), findsOneWidget);
    expect(find.text('Shed'), findsWidgets);
    expect(find.textContaining('Signed out.'), findsNothing);
  });

  testWidgets('signing out of the open kitchen leaves one list of kitchens, '
      'with nothing to go back to', (tester) async {
    await pumpPhone(tester, await createPhoneWithTwoServers());
    await openKitchensList(tester);

    await tapSettled(tester, find.text('Sign out').last);
    expect(find.text('Sign out of cabin.example.com?'), findsOneWidget);
    await tapSettled(tester, find.text('Sign out').last);

    expect(find.text('Kitchens'), findsOneWidget);
    expect(find.byType(AppIconButton), findsNothing);
    expect(find.text('home.example.com'), findsOneWidget);
  });

  testWidgets('signing out of the last one shows Connect', (tester) async {
    await pumpPhone(tester, await createSignedInPhone());
    await openKitchensList(tester);

    await signOutOfFirst(tester);

    expect(find.text('Continue'), findsOneWidget);
    expect(find.text('Sign out of home.example.com?'), findsNothing);
    expect(find.byType(AppTabBar), findsNothing);
  });

  testWidgets('signing out with the server out of reach says the phone is '
      'still listed', (tester) async {
    final phone = await createSignedInPhone();
    await pumpPhone(tester, phone);
    await openKitchensList(tester);
    phone.home.isUnreachable = true;

    await signOutOfFirst(tester);

    expect(
      find.text(
        'Signed out. home.example.com could not be reached, so this phone is '
        'still listed on your account page.',
      ),
      findsOneWidget,
    );
    expect(find.text('Continue'), findsOneWidget);
    await tester.pump(const Duration(seconds: 10));
    await tester.pumpAndSettle();
  });

  testWidgets('a sign-in that has ended is said above the tabs and in the '
      'list, and offers to sign in again', (tester) async {
    final phone = await createSignedInPhone();
    phone.home.endSignIns();
    await pumpPhone(tester, phone);

    expect(
      find.text('You are signed out of home.example.com.'),
      findsOneWidget,
    );
    expect(find.byType(AppTabBar), findsOneWidget);
    await openKitchensList(tester);
    expect(find.text('Flat'), findsWidgets);
    // Said once, beside its account.
    expect(
      find.text('You are signed out of home.example.com.'),
      findsOneWidget,
    );
    expect(find.byType(AppTabBar), findsNothing);

    await tapSettled(tester, find.text('Sign in').first);

    expect(find.textContaining('You are signed out'), findsNothing);
    expect(find.text('Sign in'), findsNothing);
  });
}
