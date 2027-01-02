// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'recipe_page.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives a recipe as the phone has it.

@ProviderFor(keptRecipe)
final keptRecipeProvider = KeptRecipeFamily._();

/// Gives a recipe as the phone has it.

final class KeptRecipeProvider
    extends
        $FunctionalProvider<
          AsyncValue<KeptRecipe>,
          KeptRecipe,
          Stream<KeptRecipe>
        >
    with $FutureModifier<KeptRecipe>, $StreamProvider<KeptRecipe> {
  /// Gives a recipe as the phone has it.
  KeptRecipeProvider._({
    required KeptRecipeFamily super.from,
    required (Kitchen, String) super.argument,
  }) : super(
         retry: null,
         name: r'keptRecipeProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$keptRecipeHash();

  @override
  String toString() {
    return r'keptRecipeProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<KeptRecipe> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<KeptRecipe> create(Ref ref) {
    final argument = this.argument as (Kitchen, String);
    return keptRecipe(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is KeptRecipeProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$keptRecipeHash() => r'a07d6ec4828cbcc4bb60dbc6e8b6bf8f291d43e8';

/// Gives a recipe as the phone has it.

final class KeptRecipeFamily extends $Family
    with $FunctionalFamilyOverride<Stream<KeptRecipe>, (Kitchen, String)> {
  KeptRecipeFamily._()
    : super(
        retry: null,
        name: r'keptRecipeProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Gives a recipe as the phone has it.

  KeptRecipeProvider call(Kitchen kitchen, String recipeId) =>
      KeptRecipeProvider._(argument: (kitchen, recipeId), from: this);

  @override
  String toString() => r'keptRecipeProvider';
}

/// Gives the large photo of one version of a recipe's, null while it is not on
/// the phone.

@ProviderFor(keptLargePhoto)
final keptLargePhotoProvider = KeptLargePhotoFamily._();

/// Gives the large photo of one version of a recipe's, null while it is not on
/// the phone.

final class KeptLargePhotoProvider
    extends
        $FunctionalProvider<
          AsyncValue<Uint8List?>,
          Uint8List?,
          Stream<Uint8List?>
        >
    with $FutureModifier<Uint8List?>, $StreamProvider<Uint8List?> {
  /// Gives the large photo of one version of a recipe's, null while it is not on
  /// the phone.
  KeptLargePhotoProvider._({
    required KeptLargePhotoFamily super.from,
    required (Kitchen, String, String) super.argument,
  }) : super(
         retry: null,
         name: r'keptLargePhotoProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$keptLargePhotoHash();

  @override
  String toString() {
    return r'keptLargePhotoProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<Uint8List?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<Uint8List?> create(Ref ref) {
    final argument = this.argument as (Kitchen, String, String);
    return keptLargePhoto(ref, argument.$1, argument.$2, argument.$3);
  }

  @override
  bool operator ==(Object other) {
    return other is KeptLargePhotoProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$keptLargePhotoHash() => r'acf83e6af98995032495d3a625549cfb80dbf013';

/// Gives the large photo of one version of a recipe's, null while it is not on
/// the phone.

final class KeptLargePhotoFamily extends $Family
    with
        $FunctionalFamilyOverride<
          Stream<Uint8List?>,
          (Kitchen, String, String)
        > {
  KeptLargePhotoFamily._()
    : super(
        retry: null,
        name: r'keptLargePhotoProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Gives the large photo of one version of a recipe's, null while it is not on
  /// the phone.

  KeptLargePhotoProvider call(
    Kitchen kitchen,
    String recipeId,
    String version,
  ) => KeptLargePhotoProvider._(
    argument: (kitchen, recipeId, version),
    from: this,
  );

  @override
  String toString() => r'keptLargePhotoProvider';
}

/// Gives the names of the cookbooks a recipe is in.

@ProviderFor(keptCookbookNames)
final keptCookbookNamesProvider = KeptCookbookNamesFamily._();

/// Gives the names of the cookbooks a recipe is in.

final class KeptCookbookNamesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<String>>,
          List<String>,
          Stream<List<String>>
        >
    with $FutureModifier<List<String>>, $StreamProvider<List<String>> {
  /// Gives the names of the cookbooks a recipe is in.
  KeptCookbookNamesProvider._({
    required KeptCookbookNamesFamily super.from,
    required (Kitchen, String) super.argument,
  }) : super(
         retry: null,
         name: r'keptCookbookNamesProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$keptCookbookNamesHash();

  @override
  String toString() {
    return r'keptCookbookNamesProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  $StreamProviderElement<List<String>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<String>> create(Ref ref) {
    final argument = this.argument as (Kitchen, String);
    return keptCookbookNames(ref, argument.$1, argument.$2);
  }

  @override
  bool operator ==(Object other) {
    return other is KeptCookbookNamesProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$keptCookbookNamesHash() => r'e1d6d220ffdd6d2dabb3a61f13545ae6ae3e1fa2';

/// Gives the names of the cookbooks a recipe is in.

final class KeptCookbookNamesFamily extends $Family
    with $FunctionalFamilyOverride<Stream<List<String>>, (Kitchen, String)> {
  KeptCookbookNamesFamily._()
    : super(
        retry: null,
        name: r'keptCookbookNamesProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Gives the names of the cookbooks a recipe is in.

  KeptCookbookNamesProvider call(Kitchen kitchen, String recipeId) =>
      KeptCookbookNamesProvider._(argument: (kitchen, recipeId), from: this);

  @override
  String toString() => r'keptCookbookNamesProvider';
}

/// The scale and units kept for a recipe.

@ProviderFor(KeptChoice)
final keptChoiceProvider = KeptChoiceFamily._();

/// The scale and units kept for a recipe.
final class KeptChoiceProvider
    extends $StreamNotifierProvider<KeptChoice, ScaleChoice> {
  /// The scale and units kept for a recipe.
  KeptChoiceProvider._({
    required KeptChoiceFamily super.from,
    required (Kitchen, String) super.argument,
  }) : super(
         retry: null,
         name: r'keptChoiceProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$keptChoiceHash();

  @override
  String toString() {
    return r'keptChoiceProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  KeptChoice create() => KeptChoice();

  @override
  bool operator ==(Object other) {
    return other is KeptChoiceProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$keptChoiceHash() => r'5759df3ff3428a3ebd5812b9c30ce850cb5ba5a6';

/// The scale and units kept for a recipe.

final class KeptChoiceFamily extends $Family
    with
        $ClassFamilyOverride<
          KeptChoice,
          AsyncValue<ScaleChoice>,
          ScaleChoice,
          Stream<ScaleChoice>,
          (Kitchen, String)
        > {
  KeptChoiceFamily._()
    : super(
        retry: null,
        name: r'keptChoiceProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// The scale and units kept for a recipe.

  KeptChoiceProvider call(Kitchen kitchen, String recipeId) =>
      KeptChoiceProvider._(argument: (kitchen, recipeId), from: this);

  @override
  String toString() => r'keptChoiceProvider';
}

/// The scale and units kept for a recipe.

abstract class _$KeptChoice extends $StreamNotifier<ScaleChoice> {
  late final _$args = ref.$arg as (Kitchen, String);
  Kitchen get kitchen => _$args.$1;
  String get recipeId => _$args.$2;

  Stream<ScaleChoice> build(Kitchen kitchen, String recipeId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<ScaleChoice>, ScaleChoice>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ScaleChoice>, ScaleChoice>,
              AsyncValue<ScaleChoice>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args.$1, _$args.$2));
  }
}
