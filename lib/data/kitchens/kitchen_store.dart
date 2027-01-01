import 'dart:async';

import 'package:kung_food/data/kitchens/kitchen_file.dart';
import 'package:kung_food/domain/kitchen_list.dart';
import 'package:kung_food/platform/app_files.dart';
import 'package:kung_food/platform/device_app_files.dart';
import 'package:kung_food/platform/device_secure_store.dart';
import 'package:kung_food/platform/secure_store.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'kitchen_store.g.dart';

/// Gives the one store of the kitchens.
@Riverpod(keepAlive: true)
KitchenStore kitchenStore(Ref ref) =>
    KitchenStore(ref.watch(appFilesProvider), ref.watch(secureStoreProvider));

/// The file of servers, accounts and kitchens, changed one change at a time.
class KitchenStore {
  KitchenStore(this._files, this._secrets);

  static const fileName = 'kitchens.json';

  /// Where a file that cannot be read is put.
  static const damagedFileName = 'kitchens.damaged.json';

  final AppFiles _files;
  final SecureStore _secrets;
  final StreamController<KitchenList> _changes = StreamController.broadcast();

  Future<KitchenList>? _loading;
  KitchenList _list = const KitchenList();
  Future<void>? _lastChange;

  /// Reads the file, the first time it is asked.
  Future<KitchenList> readKitchens() async {
    await (_loading ??= _loadFile());
    return _list;
  }

  /// Gives the list as it is, and again after each change.
  Stream<KitchenList> watchKitchens() => Stream.multi((listener) {
    final changes = _changes.stream.listen(listener.add);
    listener.onCancel = changes.cancel;
    unawaited(readKitchens().then(listener.add, onError: listener.addError));
  });

  /// Changes the list and writes it, after the changes asked for before.
  Future<KitchenList> changeKitchens(
    KitchenList Function(KitchenList) change,
  ) async {
    final before = _lastChange;
    final done = Completer<void>();
    _lastChange = done.future;
    try {
      if (before != null) await before;
      final current = await readKitchens();
      final next = change(current);
      if (identical(next, current)) return current;
      await _files.write(fileName, encodeKitchens(next));
      _list = next;
      _changes.add(next);
      return next;
    } finally {
      done.complete();
    }
  }

  Future<KitchenList> _loadFile() async {
    try {
      final bytes = await _files.read(fileName);
      final list = bytes == null ? null : decodeKitchens(bytes);
      if (list != null) return _list = list;
      if (bytes == null) {
        // A new install: the Keychain outlives an app that was deleted.
        await _secrets.deleteAll();
      } else {
        // The copy first, so that there is never no file: that is a new
        // install.
        await _files.write(damagedFileName, bytes);
      }
      await _files.write(fileName, encodeKitchens(_list));
      return _list;
    } on Object {
      // The next read tries again.
      _loading = null;
      rethrow;
    }
  }
}
