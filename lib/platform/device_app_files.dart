import 'dart:io';

import 'package:flutter/services.dart';
import 'package:kung_food/platform/app_files.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'device_app_files.g.dart';

/// Gives the app's private files.
@Riverpod(keepAlive: true)
AppFiles appFiles(Ref ref) => DeviceAppFiles();

/// A folder of the app's own. Android's rules leave it out of backups, and on
/// iPhone it is marked so.
class DeviceAppFiles implements AppFiles {
  DeviceAppFiles({this._findSupport = getApplicationSupportDirectory});

  final Future<Directory> Function() _findSupport;

  static const _channel = MethodChannel('dev.kungfood.app/files');

  Future<String>? _folder;

  @override
  Future<Uint8List?> read(String name) async {
    final file = File('${await findFolder()}/$name');
    return file.existsSync() ? file.readAsBytes() : null;
  }

  @override
  Future<void> write(String name, List<int> bytes) async {
    final path = '${await findFolder()}/$name';
    // Written whole under another name, so that a stop leaves the old file.
    final whole = await File('$path.new').writeAsBytes(bytes, flush: true);
    await whole.rename(path);
  }

  /// Makes the folder once; one that could not be made is tried again.
  @override
  Future<String> findFolder() async {
    try {
      return await (_folder ??= _createFolder());
    } on Object {
      _folder = null;
      rethrow;
    }
  }

  Future<String> _createFolder() async {
    final support = await _findSupport();
    final folder = await Directory('${support.path}/kitchens')
        .create(recursive: true);
    if (Platform.isIOS) {
      await _channel.invokeMethod<void>('excludeFromBackup', folder.path);
    }
    return folder.path;
  }
}
