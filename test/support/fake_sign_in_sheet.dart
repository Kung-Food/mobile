import 'package:flutter/services.dart';
import 'package:kung_food/platform/sheet_answer.dart';
import 'package:kung_food/platform/sign_in_sheet.dart';

/// A sheet in which [answer] plays the person.
class FakeSignInSheet implements SignInSheet {
  FakeSignInSheet(this.answer);

  Future<SheetAnswer> Function(Uri page) answer;

  /// The pages that were opened.
  final List<Uri> opened = [];

  /// What came after the app was stopped.
  Uri? keptRedirect;

  bool failsTaking = false;

  @override
  Future<SheetAnswer> open(Uri address) {
    opened.add(address);
    return answer(address);
  }

  @override
  Future<Uri?> takeRedirect() async {
    if (failsTaking) throw PlatformException(code: 'gone');
    final redirect = keptRedirect;
    keptRedirect = null;
    return redirect;
  }
}
