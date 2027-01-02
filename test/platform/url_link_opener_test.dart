import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/platform/url_link_opener.dart';
import 'package:url_launcher_platform_interface/link.dart';
import 'package:url_launcher_platform_interface/url_launcher_platform_interface.dart';

class _FakeUrlLauncher extends UrlLauncherPlatform {
  final List<(String, PreferredLaunchMode)> launched = [];

  Future<bool> Function() answerLaunch = () async => true;

  @override
  LinkDelegate? get linkDelegate => null;

  @override
  Future<bool> launchUrl(String url, LaunchOptions options) {
    launched.add((url, options.mode));
    return answerLaunch();
  }
}

void main() {
  final address = Uri.parse('https://example.com/soup');
  late _FakeUrlLauncher phone;

  setUp(() => UrlLauncherPlatform.instance = phone = _FakeUrlLauncher());

  test('a link is opened in another app, and the phone says whether it '
      'could', () async {
    expect(await const UrlLinkOpener().openLink(address), isTrue);
    phone.answerLaunch = () async => false;
    expect(await const UrlLinkOpener().openLink(address), isFalse);
    phone.answerLaunch = () async => throw PlatformException(code: 'none');
    expect(await const UrlLinkOpener().openLink(address), isFalse);

    expect(phone.launched.first, (
      'https://example.com/soup',
      PreferredLaunchMode.externalApplication,
    ));
  });
}
