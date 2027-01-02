import 'dart:io';

/// A file that only notes in [gone] that it was deleted.
class NotedFile implements File {
  NotedFile(this.path, this.gone);

  @override
  final String path;

  final List<String> gone;

  @override
  bool existsSync() => true;

  @override
  Future<File> delete({bool recursive = false}) async {
    gone.add(path);
    return this;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
