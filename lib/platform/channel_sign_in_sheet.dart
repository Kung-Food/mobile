import 'package:flutter/services.dart';
import 'package:kung_food/platform/sheet_answer.dart';
import 'package:kung_food/platform/sign_in_sheet.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'channel_sign_in_sheet.g.dart';

/// Gives the sign-in sheet of the phone.
@Riverpod(keepAlive: true)
SignInSheet signInSheet(Ref ref) => const ChannelSignInSheet();

/// The sheet made by our own Swift and Kotlin.
class ChannelSignInSheet implements SignInSheet {
  const ChannelSignInSheet();

  static const _channel = MethodChannel('dev.kungfood.app/sign_in');

  @override
  Future<SheetAnswer> open(Uri address) async {
    try {
      final answer = await _channel.invokeMethod<String>('open', '$address');
      if (answer == null) return const SheetCancelled();
      final redirect = Uri.tryParse(answer);
      return redirect == null ? const SheetFailed() : SheetRedirected(redirect);
    } on PlatformException catch (error) {
      return error.code == 'busy' ? const SheetBusy() : const SheetFailed();
    }
  }

  @override
  Future<Uri?> takeRedirect() async {
    final answer = await _channel.invokeMethod<String>('takeRedirect');
    return answer == null ? null : Uri.tryParse(answer);
  }
}
