import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:kung_food/data/database/database_files.dart';
import 'package:kung_food/data/database/device_database_files.dart';
import 'package:kung_food/data/kitchens/kitchen_repository.dart';
import 'package:kung_food/data/kitchens/kitchen_store.dart';
import 'package:kung_food/data/session/sign_in_sessions.dart';
import 'package:kung_food/data/sign_in/sign_in_repository.dart';
import 'package:kung_food/domain/connect_outcome.dart';
import 'package:kung_food/domain/kitchen_list.dart';
import 'package:kung_food/platform/channel_screen_wake.dart';
import 'package:kung_food/platform/channel_sign_in_sheet.dart';
import 'package:kung_food/platform/device_app_files.dart';
import 'package:kung_food/platform/device_clock.dart';
import 'package:kung_food/platform/device_phone_name.dart';
import 'package:kung_food/platform/device_secure_store.dart';
import 'package:kung_food/platform/phone_http_client.dart';
import 'package:kung_food/platform/sheet_answer.dart';
import 'package:kung_food/platform/url_link_opener.dart';

import 'fake_clock.dart';
import 'fake_link_opener.dart';
import 'fake_network.dart';
import 'fake_phone_name.dart';
import 'fake_screen_wake.dart';
import 'fake_secure_store.dart';
import 'fake_server.dart';
import 'fake_sign_in_sheet.dart';
import 'memory_app_files.dart';
import 'memory_database_files.dart';

/// A phone with fakes for what is the phone's, and servers to reach. What it
/// keeps stays when the app is started again.
class TestPhone {
  final FakeClock clock = FakeClock();
  final FakeSecureStore secrets = FakeSecureStore();
  final MemoryAppFiles files = MemoryAppFiles();
  final MemoryDatabaseFiles databases = MemoryDatabaseFiles();
  final FakeScreenWake screen = FakeScreenWake();
  final FakeLinkOpener links = FakeLinkOpener();

  /// What the app keeps its databases in, which is [databases] unless a test
  /// wants others.
  late DatabaseFiles databaseFiles = databases;
  late final FakeNetwork network = FakeNetwork(clock);
  late final FakeSignInSheet sheet = FakeSignInSheet(allowOnPage);

  /// The server most tests use.
  late final FakeServer home = network.findServer('home.example.com');

  /// Plays a person who allows the app on the page of its server.
  Future<SheetAnswer> allowOnPage(Uri page) async =>
      SheetRedirected(network.findServer(page.authority).allow(page));

  /// What the app's scope is given in place of the phone.
  List<Override> get overrides => [
    clockProvider.overrideWithValue(clock),
    secureStoreProvider.overrideWithValue(secrets),
    appFilesProvider.overrideWithValue(files),
    databaseFilesProvider.overrideWithValue(databaseFiles),
    signInSheetProvider.overrideWithValue(sheet),
    phoneNameProvider.overrideWithValue(const FakePhoneName()),
    phoneHttpClientProvider.overrideWithValue(network),
    screenWakeProvider.overrideWithValue(screen),
    linkOpenerProvider.overrideWithValue(links),
  ];

  /// Starts the app's data again, as after the app was stopped.
  ProviderContainer startData() =>
      ProviderContainer(overrides: overrides, retry: (_, _) => null);

  /// Signs in to a server, which is made when it is not there yet.
  Future<ConnectOutcome> signIn(
    ProviderContainer data, [
    String host = 'home.example.com',
  ]) {
    network.findServer(host);
    return data
        .read(signInRepositoryProvider)
        .connect(host, isWanted: () => true);
  }

  Future<KitchenList> readKitchens(ProviderContainer data) =>
      data.read(kitchenStoreProvider).readKitchens();

  KitchenRepository readRepository(ProviderContainer data) =>
      data.read(kitchenRepositoryProvider);

  SignInSessions readSessions(ProviderContainer data) =>
      data.read(signInSessionsProvider);
}
