/// What came of asking a sign-in for its access token.
sealed class AccessAnswer {
  const AccessAnswer();
}

/// A token to send.
final class AccessGiven extends AccessAnswer {
  const AccessGiven(this.token);

  final String token;
}

/// The sign-in has ended.
final class AccessEnded extends AccessAnswer {
  const AccessEnded();
}

/// It could not be renewed now, and is still there.
final class AccessNotRenewed extends AccessAnswer {
  const AccessNotRenewed();
}
