import 'dart:convert';
import 'dart:io';

/// Prints the files of a folder, from GitHub's answer that lists the files of a
/// tag, kept in the file given.
void main(List<String> args) {
  if (args.length != 3) {
    stderr.writeln(
      'Usage: dart tool/list_tagged_folder.dart <answer> <folder> <output>',
    );
    exitCode = 2;
    return;
  }
  try {
    final paths = listTaggedFolder(File(args[0]).readAsStringSync(), args[1]);
    File(args[2])
        .writeAsStringSync([for (final path in paths) '$path\n'].join());
  } on FormatException catch (error) {
    stderr.writeln(error.message);
    exitCode = 1;
  }
}

/// Lists the files of [folder] in GitHub's recursive tree of a tag.
List<String> listTaggedFolder(String answer, String folder) {
  const noList = FormatException("GitHub's answer is no list of files.");
  final Object? decoded;
  try {
    decoded = jsonDecode(answer);
  } on FormatException {
    throw noList;
  }
  if (decoded case {
    'tree': final List<Object?> entries,
    'truncated': final bool truncated,
  }) {
    if (truncated) {
      throw const FormatException("GitHub's list of files is truncated.");
    }
    final paths = <String>[];
    for (final entry in entries) {
      if (entry case {'type': final String type, 'path': final String path}) {
        if (type != 'blob' || !path.startsWith('$folder/')) continue;
        if (path.split('/').contains('..')) throw noList;
        paths.add(path);
      } else {
        throw noList;
      }
    }
    if (paths.isEmpty) {
      throw FormatException("GitHub's list has no file in $folder.");
    }
    return paths..sort();
  }
  throw noList;
}
