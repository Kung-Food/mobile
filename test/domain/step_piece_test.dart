import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/step_link.dart';
import 'package:kung_food/domain/step_piece.dart';

void main() {
  const text = 'Whisk the eggs with salt.';
  StepLink link(int start, int length, [String lineId = 'eggs']) =>
      StepLink(lineId: lineId, start: start, length: length);

  List<StepPiece> split(List<StepLink> links) =>
      splitStepIntoPieces(text, links, {'eggs', 'salt'});

  test('a step is cut where its links are, in the order of the text', () {
    expect(split([link(20, 4, 'salt'), link(10, 4)]), const [
      StepPiece('Whisk the '),
      StepPiece('eggs', lineId: 'eggs'),
      StepPiece(' with '),
      StepPiece('salt', lineId: 'salt'),
      StepPiece('.'),
    ]);
  });

  for (final (what, links) in [
    ('starts before the text', [link(-1, 4)]),
    ('ends after the text', [link(22, 4)]),
    ('has no length', [link(10, 0)]),
    ('names no line', [link(10, 4, 'flour')]),
  ]) {
    test('a link that $what is ignored', () {
      expect(split(links), const [StepPiece(text)]);
    });
  }

  test('a link that overlaps one before it is ignored', () {
    expect(split([link(10, 4), link(12, 6, 'salt')]), const [
      StepPiece('Whisk the '),
      StepPiece('eggs', lineId: 'eggs'),
      StepPiece(' with salt.'),
    ]);
  });
}
