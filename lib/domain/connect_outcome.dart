/// What came of connecting to a server and signing in.
sealed class ConnectOutcome {
  const ConnectOutcome();
}

/// Signed in, and listed on this phone.
final class ConnectSignedIn extends ConnectOutcome {
  const ConnectSignedIn();
}

/// The person closed the sign-in page, or another sign-in is under way.
final class ConnectCancelled extends ConnectOutcome {
  const ConnectCancelled();
}

/// The address is `http://`.
final class ConnectNotHttps extends ConnectOutcome {
  const ConnectNotHttps();
}

/// What was typed is not an address.
final class ConnectNotAnAddress extends ConnectOutcome {
  const ConnectNotAnAddress();
}

/// No connection, or no answer in time.
final class ConnectNotReached extends ConnectOutcome {
  const ConnectNotReached(this.host);

  final String host;
}

/// The phone does not trust the server's certificate.
final class ConnectUntrusted extends ConnectOutcome {
  const ConnectUntrusted(this.host);

  final String host;
}

/// What answers is not Kung Food, or one too old to say so.
final class ConnectNotKungFood extends ConnectOutcome {
  const ConnectNotKungFood(this.host);

  final String host;
}

/// The server's API level is below the app's.
final class ConnectServerTooOld extends ConnectOutcome {
  const ConnectServerTooOld(this.host);

  final String host;
}

/// The server no longer works with an app of this level.
final class ConnectAppTooOld extends ConnectOutcome {
  const ConnectAppTooOld(this.host);

  final String host;
}

/// The sign-in page or what followed it failed.
final class ConnectDidNotFinish extends ConnectOutcome {
  const ConnectDidNotFinish();
}
