import 'package:http/http.dart' as http;
import 'package:kung_food/data/api/api_problem.dart';
import 'package:kung_food/data/api/server_answer.dart';
import 'package:kung_food/data/api/server_refused_exception.dart';
import 'package:kung_food/data/api/server_unreached_exception.dart';

/// Makes one call of the generated client, on a `ServerHttpClient`, and turns
/// what it returns or throws into a [ServerAnswer].
///
/// [call] holds the generated call alone: a `TypeError` in it is read as a
/// body that was not understood.
Future<ServerAnswer<T>> askServer<T>(Future<T> Function() call) async {
  try {
    return Answered(await call());
  } on ServerRefusedException catch (refusal) {
    return Refused(ApiProblem.readBody(refusal.status, refusal.body));
  } on ServerUnreachedException catch (error) {
    return NotReached<T>(isCertificateUntrusted: error.isCertificateUntrusted);
  } on FormatException catch (error) {
    // Its toString has the body in it.
    return NotUnderstood(error.message);
  } on TypeError catch (error) {
    return NotUnderstood('$error');
  } on ArgumentError catch (error) {
    final wrong = _describeDecoderError(error);
    if (wrong == null) rethrow;
    return NotUnderstood(wrong);
  } on http.ClientException catch (error) {
    // The generated client throws this for a success it did not expect.
    return NotUnderstood(error.message);
  }
}

/// Says what was wrong when [error] is one the generated decoder throws, and
/// nothing when it is another, such as for a request we built wrongly.
String? _describeDecoderError(ArgumentError error) {
  final message = error.message;
  // A list of values gives its name and no message.
  if (error.name != null && message == null) {
    return 'Not a value of ${error.name}.';
  }
  const starts = [
    'Missing required property: ',
    'Expected a string discriminator: ',
    'Expected a JSON value.',
  ];
  return message is String && starts.any(message.startsWith) ? message : null;
}
