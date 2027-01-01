// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'kitchen_actions.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// What a person does with kitchens.

@ProviderFor(KitchenActions)
final kitchenActionsProvider = KitchenActionsProvider._();

/// What a person does with kitchens.
final class KitchenActionsProvider
    extends $NotifierProvider<KitchenActions, void> {
  /// What a person does with kitchens.
  KitchenActionsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'kitchenActionsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$kitchenActionsHash();

  @$internal
  @override
  KitchenActions create() => KitchenActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$kitchenActionsHash() => r'1195fb87877982937e8e0d20519515e2bc7756b5';

/// What a person does with kitchens.

abstract class _$KitchenActions extends $Notifier<void> {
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
