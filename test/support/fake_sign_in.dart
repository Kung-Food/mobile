/// One phone's sign-in at a fake server, with what ADR 0678 keeps of it.
class FakeSignIn {
  /// The refresh token used last.
  String? usedLast;

  /// Each refresh token, with the one it was given for.
  final Map<String, String?> givenFor = {};

  /// When each token that was used last was replaced.
  final Map<String, DateTime> replacedAt = {};

  bool isEnded = false;
}
