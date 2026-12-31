import 'package:flutter_test/flutter_test.dart';

import '../../tool/prepare_api_document.dart';

Map<String, Object?> _makeDocument({
  Map<String, Object?> paths = const {},
  Map<String, Object?> schemas = const {},
}) => {
  'openapi': '3.2.0',
  'paths': paths,
  'components': {'schemas': schemas},
};

Map<String, Object?> _makeOperation(String id) => {'operationId': id};

final _paths = {
  '/a': {'get': _makeOperation('ReadA'), 'post': _makeOperation('WriteA')},
  '/b': {'parameters': <Object?>[], 'get': _makeOperation('ReadB')},
};

Object? _prepareSchema(Map<String, Object?> schema) {
  final prepared = prepareApiDocument(
    _makeDocument(schemas: {'S': schema}),
    [],
  );
  return ((prepared['components']! as Map)['schemas'] as Map)['S'];
}

Matcher _failsNaming(String name) => throwsA(
  isA<FormatException>().having(
    (error) => error.message,
    'message',
    contains(name),
  ),
);

void main() {
  test('only the listed operations are kept, and only their paths', () {
    final prepared = prepareApiDocument(_makeDocument(paths: _paths), [
      'WriteA',
    ]);

    expect(prepared['paths'], {
      '/a': {'post': _makeOperation('WriteA')},
    });
  });

  test('what a path gives to all its operations is kept with them', () {
    final prepared = prepareApiDocument(_makeDocument(paths: _paths), [
      'ReadB',
    ]);

    expect(prepared['paths'], {'/b': _paths['/b']});
  });

  test('stops on an operation the document does not have, naming it', () {
    expect(
      () =>
          prepareApiDocument(_makeDocument(paths: _paths), ['ReadA', 'ReadC']),
      _failsNaming('ReadC'),
    );
  });

  test('stops on an operation listed twice, naming it', () {
    expect(
      () =>
          prepareApiDocument(_makeDocument(paths: _paths), ['ReadA', 'ReadA']),
      _failsNaming('ReadA'),
    );
  });

  test('stops on a list that is not sorted, naming the first out of place', () {
    expect(
      () => prepareApiDocument(_makeDocument(paths: _paths), [
        'ReadA',
        'WriteA',
        'ReadB',
      ]),
      _failsNaming('ReadB is out of order'),
    );
  });

  test('the list has one operation on each line', () {
    expect(readOperationList('ReadA\r\nReadB\n\n'), ['ReadA', 'ReadB']);
  });

  for (final number in ['integer', 'number']) {
    test('a $number that may also be a string is only a $number', () {
      expect(
        _prepareSchema({
          'type': [number, 'string'],
          'pattern': r'^\d+$',
          'format': 'int32',
        }),
        {'type': number, 'format': 'int32'},
      );
    });

    test('such a $number that may be null still may be', () {
      expect(
        _prepareSchema({
          'type': ['null', number, 'string'],
          'pattern': r'^\d+$',
        }),
        {
          'type': ['null', number],
        },
      );
    });
  }

  test('a number or string with no pattern is not the one ASP.NET writes', () {
    const schema = {
      'type': ['integer', 'string'],
    };

    expect(_prepareSchema(schema), schema);
  });

  test('a string that may be null keeps its pattern', () {
    const schema = {
      'type': ['null', 'string'],
      'pattern': r'^\d+$',
    };

    expect(_prepareSchema(schema), schema);
  });

  test('a list of values loses null and says it is of strings', () {
    expect(
      _prepareSchema({
        'enum': ['week', 'tonight', null],
      }),
      {
        'enum': ['week', 'tonight'],
        'type': 'string',
      },
    );
  });

  test('stops on a list with null and values that are not strings', () {
    expect(
      () => _prepareSchema({
        'enum': [1, 2, null],
      }),
      _failsNaming('components/schemas/S'),
    );
  });

  test('a list of values without null stays as it is', () {
    const schema = {
      'enum': ['week', 'tonight'],
    };

    expect(_prepareSchema(schema), schema);
  });

  test('a number deep in an operation is changed too', () {
    final prepared = prepareApiDocument(
      _makeDocument(
        paths: {
          '/a': {
            'get': {
              'operationId': 'ReadA',
              'parameters': [
                {
                  'schema': {
                    'type': ['integer', 'string'],
                    'pattern': r'^\d+$',
                  },
                },
              ],
            },
          },
        },
      ),
      ['ReadA'],
    );

    expect('$prepared', contains('schema: {type: integer}'));
  });
}
