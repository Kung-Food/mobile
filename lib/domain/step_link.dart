/// A span of a step's text that stands for an ingredient line.
class StepLink {
  const StepLink({
    required this.lineId,
    required this.start,
    required this.length,
  });

  final String lineId;

  /// In UTF-16 code units, as is [length].
  final int start;

  final int length;
}
