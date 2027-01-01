// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel_sign_in_sheet.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the sign-in sheet of the phone.

@ProviderFor(signInSheet)
final signInSheetProvider = SignInSheetProvider._();

/// Gives the sign-in sheet of the phone.

final class SignInSheetProvider
    extends $FunctionalProvider<SignInSheet, SignInSheet, SignInSheet>
    with $Provider<SignInSheet> {
  /// Gives the sign-in sheet of the phone.
  SignInSheetProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signInSheetProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signInSheetHash();

  @$internal
  @override
  $ProviderElement<SignInSheet> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SignInSheet create(Ref ref) {
    return signInSheet(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignInSheet value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignInSheet>(value),
    );
  }
}

String _$signInSheetHash() => r'afbb30e446afc9e0d7601e2745fea162b5fbb33e';
