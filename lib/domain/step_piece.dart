import 'package:kung_food/domain/step_link.dart';

/// A part of a step's text, which may stand for an ingredient line.
class StepPiece {
  const StepPiece(this.text, {this.lineId});

  final String text;
  final String? lineId;

  @override
  bool operator ==(Object other) =>
      other is StepPiece && other.text == text && other.lineId == lineId;

  @override
  int get hashCode => Object.hash(text, lineId);

  @override
  String toString() => lineId == null ? text : '[$text -> $lineId]';
}

/// Cuts a step's text where its links are. A link that does not fit the text,
/// overlaps one before it or names none of [lineIds] is ignored.
List<StepPiece> splitStepIntoPieces(
  String text,
  List<StepLink> links,
  Set<String> lineIds,
) {
  final pieces = <StepPiece>[];
  var at = 0;
  for (final link in [...links]..sort((a, b) => a.start.compareTo(b.start))) {
    final end = link.start + link.length;
    if (link.start < at ||
        link.length < 1 ||
        end > text.length ||
        !lineIds.contains(link.lineId)) {
      continue;
    }
    if (link.start > at) pieces.add(StepPiece(text.substring(at, link.start)));
    pieces.add(StepPiece(text.substring(link.start, end), lineId: link.lineId));
    at = end;
  }
  if (at < text.length) pieces.add(StepPiece(text.substring(at)));
  return pieces;
}
