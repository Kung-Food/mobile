import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/data/api/api_problem.dart';

void main() {
  test('a problem has its members, also those only it has', () {
    final problem = ApiProblem.readBody(
      409,
      '{"type": "urn:kungfood:problem:recipe-changed", "title": "Changed", "detail": "Read it '
      'again.", "field": "name", "status": 409, "version": 4}',
    );

    expect(problem.status, 409);
    expect(problem.type, 'urn:kungfood:problem:recipe-changed');
    expect(problem.title, 'Changed');
    expect(problem.detail, 'Read it again.');
    expect(problem.field, 'name');
    expect(problem.members['version'], 4);
    expect(problem.members['type'], 'urn:kungfood:problem:recipe-changed');
  });

  const bodies = {
    'a page of HTML': '<html><body>Bad gateway</body></html>',
    'nothing': '',
    'a list': '["a"]',
    'a number': '7',
    'null': 'null',
  };
  for (final MapEntry(key: name, value: body) in bodies.entries) {
    test('a body that is $name leaves all but the status empty', () {
      final problem = ApiProblem.readBody(502, body);

      expect(problem.status, 502);
      expect(problem.type, isNull);
      expect(problem.title, isNull);
      expect(problem.detail, isNull);
      expect(problem.field, isNull);
      expect(problem.members, isEmpty);
    });
  }

  test('a member of another type is not read, but is still a member', () {
    final problem = ApiProblem.readBody(
      400,
      '{"type": 1, "title": [], "detail": {}, "field": true}',
    );

    expect(problem.type, isNull);
    expect(problem.title, isNull);
    expect(problem.detail, isNull);
    expect(problem.field, isNull);
    expect(problem.members, hasLength(4));
  });
}
