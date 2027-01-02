// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'shown_recipes.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives what the list shows, null until the phone has read it.

@ProviderFor(shownRecipes)
final shownRecipesProvider = ShownRecipesFamily._();

/// Gives what the list shows, null until the phone has read it.

final class ShownRecipesProvider
    extends $FunctionalProvider<ShownRecipes?, ShownRecipes?, ShownRecipes?>
    with $Provider<ShownRecipes?> {
  /// Gives what the list shows, null until the phone has read it.
  ShownRecipesProvider._({
    required ShownRecipesFamily super.from,
    required Kitchen super.argument,
  }) : super(
         retry: null,
         name: r'shownRecipesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$shownRecipesHash();

  @override
  String toString() {
    return r'shownRecipesProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<ShownRecipes?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  ShownRecipes? create(Ref ref) {
    final argument = this.argument as Kitchen;
    return shownRecipes(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ShownRecipes? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ShownRecipes?>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is ShownRecipesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$shownRecipesHash() => r'accc9df28f332fd187c6a9c73529260daba92baf';

/// Gives what the list shows, null until the phone has read it.

final class ShownRecipesFamily extends $Family
    with $FunctionalFamilyOverride<ShownRecipes?, Kitchen> {
  ShownRecipesFamily._()
    : super(
        retry: null,
        name: r'shownRecipesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Gives what the list shows, null until the phone has read it.

  ShownRecipesProvider call(Kitchen kitchen) =>
      ShownRecipesProvider._(argument: kitchen, from: this);

  @override
  String toString() => r'shownRecipesProvider';
}
