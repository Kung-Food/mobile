/// The tables one part of the Kitchen engine is tested on: the JSON files of
/// [folder] whose names [takes] accepts.
class TableSet {
  const TableSet(this.folder, [this.takes = _takeEvery]);

  /// Under the Kitchen's fixtures, empty for the fixtures folder itself.
  final String folder;

  final bool Function(String fileName) takes;

  /// Whether [path], from the fixtures folder, is one of these tables.
  bool holds(String path) {
    final at = path.lastIndexOf('/');
    final parent = at < 0 ? '' : path.substring(0, at);
    final name = path.substring(at + 1);
    return parent == folder && name.endsWith('.json') && takes(name);
  }
}

bool _takeEvery(String fileName) => true;
