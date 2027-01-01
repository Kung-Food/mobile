import 'package:kung_food/data/api/api_problem.dart';

/// What came of asking a server.
sealed class ServerAnswer<T> {
  const ServerAnswer();
}

/// A success that was understood.
final class Answered<T> extends ServerAnswer<T> {
  const Answered(this.value);

  final T value;
}

/// Any status that is no success.
final class Refused<T> extends ServerAnswer<T> {
  const Refused(this.problem);

  final ApiProblem problem;
}

/// No connection, no whole answer in time, or one that is not HTTP.
final class NotReached<T> extends ServerAnswer<T> {
  const NotReached({this.isCertificateUntrusted = false});

  /// The phone did not trust the server's certificate.
  final bool isCertificateUntrusted;
}

/// A success that is not what the API document says.
final class NotUnderstood<T> extends ServerAnswer<T> {
  const NotUnderstood(this.reason);

  /// What was wrong, for a log. It holds nothing of the body.
  final String reason;
}
