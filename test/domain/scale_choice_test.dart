import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/scale_choice.dart';

void main() {
  test('a scale is a whole number or a fraction above zero', () {
    for (final text in [
      '1',
      '2',
      '1/2',
      '23/15',
      '999999999',
      '1000000000/136077711',
      '${'1' * 30}/${'9' * 30}',
    ]) {
      expect('${readScale(text)}', isNot('null'), reason: text);
    }
    for (final text in [
      '0',
      '01',
      '1/0',
      '1/',
      '/2',
      '1.5',
      '-1',
      '',
      '1' * 31,
      '1/${'1' * 31}',
    ]) {
      expect(readScale(text), isNull, reason: text);
    }
  });
}
