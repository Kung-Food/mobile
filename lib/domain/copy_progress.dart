/// How far the copy of a household's recipes is.
class CopyProgress {
  const CopyProgress({
    required this.kept,
    required this.total,
    required this.isWhole,
  });

  final int kept;

  /// How many the server had when last asked.
  final int total;

  /// Whether it was ever whole.
  final bool isWhole;
}
