import 'package:kung_food/platform/link_opener.dart';

/// A phone that notes the links it is asked to open.
class FakeLinkOpener implements LinkOpener {
  final List<Uri> opened = [];

  bool canOpen = true;

  @override
  Future<bool> openLink(Uri address) async {
    opened.add(address);
    return canOpen;
  }
}
