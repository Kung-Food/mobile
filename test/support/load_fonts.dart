import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the app's own fonts, so that text takes the room it takes on a phone.
Future<void> loadFonts() async {
  const fonts = {
    'Inter': 'fonts/Inter.ttf',
    'Bricolage Grotesque': 'fonts/BricolageGrotesque.ttf',
  };
  for (final MapEntry(key: family, value: path) in fonts.entries) {
    final bytes = File(path).readAsBytesSync();
    await (FontLoader(
      family,
    )..addFont(Future.value(ByteData.sublistView(bytes)))).load();
  }
}
