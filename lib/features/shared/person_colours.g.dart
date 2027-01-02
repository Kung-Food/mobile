// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'person_colours.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives everyone with a verdict on a recipe of the kitchen, by name.

@ProviderFor(recipePeople)
final recipePeopleProvider = RecipePeopleFamily._();

/// Gives everyone with a verdict on a recipe of the kitchen, by name.

final class RecipePeopleProvider
    extends $FunctionalProvider<List<Person>, List<Person>, List<Person>>
    with $Provider<List<Person>> {
  /// Gives everyone with a verdict on a recipe of the kitchen, by name.
  RecipePeopleProvider._({
    required RecipePeopleFamily super.from,
    required Kitchen super.argument,
  }) : super(
         retry: null,
         name: r'recipePeopleProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$recipePeopleHash();

  @override
  String toString() {
    return r'recipePeopleProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<List<Person>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Person> create(Ref ref) {
    final argument = this.argument as Kitchen;
    return recipePeople(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Person> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Person>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is RecipePeopleProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$recipePeopleHash() => r'5949be6b1c411f4489645192dda80b5f3d4cd5f4';

/// Gives everyone with a verdict on a recipe of the kitchen, by name.

final class RecipePeopleFamily extends $Family
    with $FunctionalFamilyOverride<List<Person>, Kitchen> {
  RecipePeopleFamily._()
    : super(
        retry: null,
        name: r'recipePeopleProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Gives everyone with a verdict on a recipe of the kitchen, by name.

  RecipePeopleProvider call(Kitchen kitchen) =>
      RecipePeopleProvider._(argument: kitchen, from: this);

  @override
  String toString() => r'recipePeopleProvider';
}

/// Gives each person's colour, by eater id.

@ProviderFor(personColours)
final personColoursProvider = PersonColoursFamily._();

/// Gives each person's colour, by eater id.

final class PersonColoursProvider
    extends
        $FunctionalProvider<
          Map<String, int>,
          Map<String, int>,
          Map<String, int>
        >
    with $Provider<Map<String, int>> {
  /// Gives each person's colour, by eater id.
  PersonColoursProvider._({
    required PersonColoursFamily super.from,
    required Kitchen super.argument,
  }) : super(
         retry: null,
         name: r'personColoursProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$personColoursHash();

  @override
  String toString() {
    return r'personColoursProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $ProviderElement<Map<String, int>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Map<String, int> create(Ref ref) {
    final argument = this.argument as Kitchen;
    return personColours(ref, argument);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Map<String, int> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Map<String, int>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PersonColoursProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$personColoursHash() => r'15c73bc176ff2b8e115f5ea390d042eee31eb03a';

/// Gives each person's colour, by eater id.

final class PersonColoursFamily extends $Family
    with $FunctionalFamilyOverride<Map<String, int>, Kitchen> {
  PersonColoursFamily._()
    : super(
        retry: null,
        name: r'personColoursProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// Gives each person's colour, by eater id.

  PersonColoursProvider call(Kitchen kitchen) =>
      PersonColoursProvider._(argument: kitchen, from: this);

  @override
  String toString() => r'personColoursProvider';
}
