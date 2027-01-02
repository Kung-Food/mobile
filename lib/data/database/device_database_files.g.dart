// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'device_database_files.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Gives the database files of the phone.

@ProviderFor(databaseFiles)
final databaseFilesProvider = DatabaseFilesProvider._();

/// Gives the database files of the phone.

final class DatabaseFilesProvider
    extends $FunctionalProvider<DatabaseFiles, DatabaseFiles, DatabaseFiles>
    with $Provider<DatabaseFiles> {
  /// Gives the database files of the phone.
  DatabaseFilesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'databaseFilesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$databaseFilesHash();

  @$internal
  @override
  $ProviderElement<DatabaseFiles> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  DatabaseFiles create(Ref ref) {
    return databaseFiles(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DatabaseFiles value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DatabaseFiles>(value),
    );
  }
}

String _$databaseFilesHash() => r'8930dbb5f234f63e04402824caf4e67247c1defc';
