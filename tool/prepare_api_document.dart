import 'dart:convert';
import 'dart:io';

const _document = 'server_files/src/web/openapi.json';
const _list = 'tool/api_operations.txt';
const _methods = {
  'get',
  'put',
  'post',
  'delete',
  'options',
  'head',
  'patch',
  'trace',
  'query',
};

/// Writes the copy of the server's API document that the client is generated
/// from to the file given.
void main(List<String> args) {
  if (args.length != 1) {
    stderr.writeln('Usage: dart tool/prepare_api_document.dart <file>');
    exitCode = 2;
    return;
  }
  try {
    final prepared = prepareApiDocument(
      jsonDecode(File(_document).readAsStringSync()) as Map<String, Object?>,
      readOperationList(File(_list).readAsStringSync()),
    );
    File(args.single)
      ..createSync(recursive: true)
      ..writeAsStringSync(jsonEncode(prepared));
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = 1;
  }
}

/// Reads the operation ids of the list, one on each line.
List<String> readOperationList(String text) => [
  for (final line in const LineSplitter().convert(text))
    if (line.trim().isNotEmpty) line.trim(),
];

/// Cuts an API document to the operations listed, and rewrites what the
/// generator cannot read.
Map<String, Object?> prepareApiDocument(
  Map<String, Object?> document,
  List<String> operations,
) {
  final listed = <String>{};
  for (final operation in operations) {
    if (!listed.add(operation)) {
      throw FormatException('$operation is listed twice in $_list.');
    }
  }

  for (var at = 1; at < operations.length; at++) {
    if (operations[at].compareTo(operations[at - 1]) < 0) {
      throw FormatException(
        '${operations[at]} is out of order in $_list, which is sorted.',
      );
    }
  }

  final found = <String>{};
  final paths = <String, Object?>{};
  final all = document['paths']! as Map<String, Object?>;
  for (final MapEntry(key: path, value: item) in all.entries) {
    final kept = <String, Object?>{};
    var keepsOperation = false;
    for (final MapEntry(:key, :value)
        in (item! as Map<String, Object?>).entries) {
      if (!_methods.contains(key)) {
        kept[key] = value;
        continue;
      }
      final id = (value! as Map<String, Object?>)['operationId'];
      if (!listed.contains(id)) continue;
      found.add(id! as String);
      kept[key] = value;
      keepsOperation = true;
    }
    if (keepsOperation) paths[path] = kept;
  }

  final missing = listed.difference(found);
  if (missing.isNotEmpty) {
    throw FormatException(
      '$_document has no operation ${missing.join(', ')}, listed in $_list.',
    );
  }
  return _rewrite({...document, 'paths': paths}, '')! as Map<String, Object?>;
}

/// Takes "or a string" from numbers and `null` from lists of values, in the
/// part of the document at [path].
Object? _rewrite(Object? node, String path) {
  String join(Object step) => path.isEmpty ? '$step' : '$path/$step';

  if (node is List<Object?>) {
    return [for (final (at, item) in node.indexed) _rewrite(item, join(at))];
  }
  if (node is! Map<String, Object?>) return node;
  final result = <String, Object?>{
    for (final MapEntry(:key, :value) in node.entries)
      key: _rewrite(value, join(key)),
  };
  // ASP.NET writes a number as "or a string" together with a pattern.
  if (result['type'] case final List<Object?> types
      when result.containsKey('pattern') &&
          types.contains('string') &&
          (types.contains('integer') || types.contains('number'))) {
    final others = types.where((type) => type != 'string').toList();
    result['type'] = others.length == 1 ? others.single : others;
    result.remove('pattern');
  }
  if (result['enum'] case final List<Object?> values
      when values.contains(null)) {
    final others = values.where((value) => value != null).toList();
    if (others.any((value) => value is! String)) {
      throw FormatException(
        '$_document: the list of values at $path has null and values that are '
        'not strings: ${others.join(', ')}.',
      );
    }
    result['enum'] = others;
    result['type'] = 'string';
  }
  return result;
}
