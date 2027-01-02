// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'channel_screen_wake.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the screen of the phone.

@ProviderFor(screenWake)
final screenWakeProvider = ScreenWakeProvider._();

/// Gives the screen of the phone.

final class ScreenWakeProvider
    extends $FunctionalProvider<ScreenWake, ScreenWake, ScreenWake>
    with $Provider<ScreenWake> {
  /// Gives the screen of the phone.
  ScreenWakeProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'screenWakeProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$screenWakeHash();

  @$internal
  @override
  $ProviderElement<ScreenWake> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ScreenWake create(Ref ref) {
    return screenWake(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScreenWake value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ScreenWake>(value),
    );
  }
}

String _$screenWakeHash() => r'5ecbf43e7b59063f9d7daefda5a810d7dfefddbe';
