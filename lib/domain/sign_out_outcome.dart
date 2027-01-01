/// What came of signing out, which always takes the account off the phone.
sealed class SignOutOutcome {
  const SignOutOutcome();
}

/// The server ended the sign-in, or there was none left to end.
final class SignedOut extends SignOutOutcome {
  const SignedOut();
}

/// The server could not be told.
final class SignedOutHereOnly extends SignOutOutcome {
  const SignedOutHereOnly(this.host);

  final String host;
}
