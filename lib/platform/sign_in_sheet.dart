import 'package:kung_food/platform/sheet_answer.dart';

/// The phone's own sign-in sheet, which shares the browser's session.
abstract interface class SignInSheet {
  /// Shows a page until it goes to the app's address or is closed.
  Future<SheetAnswer> open(Uri address);

  /// Takes an answer that came after the app was stopped, or null.
  Future<Uri?> takeRedirect();
}
