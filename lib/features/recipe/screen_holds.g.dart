// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'screen_holds.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the one count of who holds the screen on.

@ProviderFor(screenHolds)
final screenHoldsProvider = ScreenHoldsProvider._();

/// Gives the one count of who holds the screen on.

final class ScreenHoldsProvider
    extends $FunctionalProvider<ScreenHolds, ScreenHolds, ScreenHolds>
    with $Provider<ScreenHolds> {
  /// Gives the one count of who holds the screen on.
  ScreenHoldsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'screenHoldsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$screenHoldsHash();

  @$internal
  @override
  $ProviderElement<ScreenHolds> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ScreenHolds create(Ref ref) {
    return screenHolds(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ScreenHolds value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ScreenHolds>(value),
    );
  }
}

String _$screenHoldsHash() => r'cf55a4c6a20fc2f36215b8f62d150b8847c64bc1';
