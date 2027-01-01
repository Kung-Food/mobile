// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'signing_in.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What a person does to sign in.

@ProviderFor(SigningIn)
final signingInProvider = SigningInProvider._();

/// What a person does to sign in.
final class SigningInProvider extends $NotifierProvider<SigningIn, void> {
  /// What a person does to sign in.
  SigningInProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'signingInProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$signingInHash();

  @$internal
  @override
  SigningIn create() => SigningIn();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$signingInHash() => r'85989e4ef43a1b2248de77fa5113855d81357e69';

/// What a person does to sign in.

abstract class _$SigningIn extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
