// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_phone_name.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the name of this phone's model.

@ProviderFor(phoneName)
final phoneNameProvider = PhoneNameProvider._();

/// Gives the name of this phone's model.

final class PhoneNameProvider
    extends $FunctionalProvider<PhoneName, PhoneName, PhoneName>
    with $Provider<PhoneName> {
  /// Gives the name of this phone's model.
  PhoneNameProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'phoneNameProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$phoneNameHash();

  @$internal
  @override
  $ProviderElement<PhoneName> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PhoneName create(Ref ref) {
    return phoneName(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PhoneName value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PhoneName>(value),
    );
  }
}

String _$phoneNameHash() => r'8449af3f00a91ebc09a504656f6df74945ee78fb';
