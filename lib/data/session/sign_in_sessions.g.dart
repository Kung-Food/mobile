// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'sign_in_sessions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the sign-ins, kept while the app lives.

@ProviderFor(signInSessions)
final signInSessionsProvider = SignInSessionsProvider._();

/// Gives the sign-ins, kept while the app lives.

final class SignInSessionsProvider
    extends $FunctionalProvider<SignInSessions, SignInSessions, SignInSessions>
    with $Provider<SignInSessions> {
  /// Gives the sign-ins, kept while the app lives.
  SignInSessionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signInSessionsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signInSessionsHash();

  @$internal
  @override
  $ProviderElement<SignInSessions> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  SignInSessions create(Ref ref) {
    return signInSessions(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SignInSessions value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SignInSessions>(value),
    );
  }
}

String _$signInSessionsHash() => r'e920716835cb0b1d96b9558f2eb85ed6610ad3b7';
