import 'dart:convert';

import 'package:kung_food/data/api/ask_server.dart';

/// Reads a kept body as a generated type, or gives null where `askServer`
/// would say it was not understood, as when a field is now required.
T? readKeptBody<T extends Object>(
  String body,
  T Function(Map<String, Object?> json) read,
) {
  try {
    return read(jsonDecode(body) as Map<String, Object?>);
  } on FormatException {
    return null;
  } on TypeError {
    return null;
  } on ArgumentError catch (error) {
    if (describeDecoderError(error) == null) rethrow;
    return null;
  }
}
