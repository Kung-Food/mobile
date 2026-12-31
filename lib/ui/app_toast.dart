/// One short message.
class AppToast {
  const AppToast({
    required this.id,
    required this.words,
    this.isFailure = false,
    this.undo,
  });

  final int id;
  final String words;
  final bool isFailure;
  final Future<String?> Function()? undo;
}
