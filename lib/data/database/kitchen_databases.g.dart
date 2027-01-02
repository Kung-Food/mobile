// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kitchen_databases.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the one keeper of the databases.

@ProviderFor(kitchenDatabases)
final kitchenDatabasesProvider = KitchenDatabasesProvider._();

/// Gives the one keeper of the databases.

final class KitchenDatabasesProvider
    extends
        $FunctionalProvider<
          KitchenDatabases,
          KitchenDatabases,
          KitchenDatabases
        >
    with $Provider<KitchenDatabases> {
  /// Gives the one keeper of the databases.
  KitchenDatabasesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'kitchenDatabasesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$kitchenDatabasesHash();

  @$internal
  @override
  $ProviderElement<KitchenDatabases> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  KitchenDatabases create(Ref ref) {
    return kitchenDatabases(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(KitchenDatabases value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<KitchenDatabases>(value),
    );
  }
}

String _$kitchenDatabasesHash() => r'788aad11cb6706384f6885ffc91166368a799e81';
