import 'package:flutter/services.dart';
import 'package:kung_food/platform/link_opener.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:url_launcher/url_launcher.dart';

part 'url_link_opener.g.dart';

/// Gives what opens the links of the app.
@Riverpod(keepAlive: true)
LinkOpener linkOpener(Ref ref) => const UrlLinkOpener();

/// Opens a link in the app the phone has for it.
class UrlLinkOpener implements LinkOpener {
  const UrlLinkOpener();

  @override
  Future<bool> openLink(Uri address) async {
    try {
      return await launchUrl(address, mode: LaunchMode.externalApplication);
    } on PlatformException {
      return false;
    }
  }
}
