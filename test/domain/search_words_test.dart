import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/search_words.dart';

void main() {
  test('case and accents are folded', () {
    expect(
      foldForSearch('Crème BRÛLÉE à l\u2019Ancienne'),
      "creme brulee a l'ancienne",
    );
    expect(foldForSearch('Cre\u0301pes'), 'crepes');
  });

  test('letters with no accent to take off are written plainly', () {
    expect(
      foldForSearch('Smørrebrød Łódź đ ð Þ æ œ ß ı'),
      'smorrebrod lodz d d th ae oe ss i',
    );
    expect(foldForSearch('\u2018a\u2019 \u201Cb\u201D'), "'a' \"b\"");
  });

  test('marks that are no accent stay', () {
    expect(foldForSearch('がんも'), 'がんも');
    expect(splitSearchWords('ぎょうざ दाल'), hasLength(2));
  });

  test('a typed text is words, each folded', () {
    expect(splitSearchWords('  Lemon,  CHICKEN '), [
      ['lemon'],
      ['chicken'],
    ]);
    expect(splitSearchWords(' - '), isEmpty);
  });

  for (final (typed, alternatives) in [
    ('limes', ['limes', 'lime', 'lim']),
    ('tomatoes', ['tomatoes', 'tomatoe', 'tomato']),
    ('berries', ['berries', 'berrie', 'berri', 'berry']),
    ('curry', ['curry', 'curries']),
    ('glass', ['glass']),
    ('gas', ['gas']),
    ('pies', ['pies', 'pie']),
  ]) {
    test('$typed is also found as its other forms', () {
      expect(splitSearchWords(typed).single, alternatives);
    });
  }

  test('only 200 characters and 10 words are read', () {
    expect(splitSearchWords(List.filled(12, 'a').join(' ')), hasLength(10));
    expect(splitSearchWords('${'a' * 200} b'), hasLength(1));
  });
}
