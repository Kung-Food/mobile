// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kitchen_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the one store of the kitchens.

@ProviderFor(kitchenStore)
final kitchenStoreProvider = KitchenStoreProvider._();

/// Gives the one store of the kitchens.

final class KitchenStoreProvider
    extends $FunctionalProvider<KitchenStore, KitchenStore, KitchenStore>
    with $Provider<KitchenStore> {
  /// Gives the one store of the kitchens.
  KitchenStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'kitchenStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$kitchenStoreHash();

  @$internal
  @override
  $ProviderElement<KitchenStore> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  KitchenStore create(Ref ref) {
    return kitchenStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(KitchenStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<KitchenStore>(value),
    );
  }
}

String _$kitchenStoreHash() => r'a69abb6259703b7ebe3ae58295426bf6a783f9ec';
