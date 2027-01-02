import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/list_tagged_folder.dart';

String _makeAnswer(List<(String, String)> entries, {bool truncated = false}) =>
    jsonEncode({
      'tree': [
        for (final (type, path) in entries) {'type': type, 'path': path},
      ],
      'truncated': truncated,
    });

Matcher _failsSaying(String words) => throwsA(
  isA<FormatException>().having(
    (error) => error.message,
    'message',
    contains(words),
  ),
);

void main() {
  test('the files of the folder are listed, in its folders too', () {
    final answer = _makeAnswer([
      ('blob', 'a/b.json'),
      ('tree', 'a/c'),
      ('blob', 'a/c/d.json'),
      ('blob', 'a-other/e.json'),
      ('blob', 'f.json'),
    ]);

    expect(listTaggedFolder(answer, 'a'), ['a/b.json', 'a/c/d.json']);
  });

  test('a list that was cut short is refused', () {
    final answer = _makeAnswer([('blob', 'a/b.json')], truncated: true);

    expect(() => listTaggedFolder(answer, 'a'), _failsSaying('truncated'));
  });

  test('an answer without a file of the folder is refused', () {
    expect(
      () => listTaggedFolder(_makeAnswer([('blob', 'f.json')]), 'a'),
      _failsSaying('no file'),
    );
  });

  test('what is no list of files is refused', () {
    for (final answer in [
      '',
      '<html></html>',
      '[]',
      '{"message": "Not Found"}',
      '{"tree": [1], "truncated": false}',
    ]) {
      expect(
        () => listTaggedFolder(answer, 'a'),
        _failsSaying('no list of files'),
        reason: answer,
      );
    }
  });

  test('a path that would leave the folder is refused', () {
    final answer = _makeAnswer([('blob', 'a/../../b.json')]);

    expect(() => listTaggedFolder(answer, 'a'), _failsSaying('no list'));
  });
}
