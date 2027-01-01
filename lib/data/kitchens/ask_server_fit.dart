import 'package:kung_food/data/api/ask_server.dart';
import 'package:kung_food/data/api/generated/api.dart';
import 'package:kung_food/data/api/server_answer.dart';
import 'package:kung_food/data/api/server_http_client.dart';
import 'package:kung_food/domain/connect_outcome.dart';
import 'package:kung_food/domain/server_address.dart';
import 'package:kung_food/domain/server_fit.dart';

/// Asks an address what it is, without a token. Gives the fit of a Kung Food
/// server, or why there is none.
Future<({ServerFit? fit, ConnectOutcome? failure})> askServerFit(
  ServerHttpClient client,
  ServerAddress server,
) async {
  final api = Api(client, baseUrl: Uri.parse(server.origin));
  final answer = await askServer(() => api.server.getServer());
  final notKungFood = (fit: null, failure: ConnectNotKungFood(server.host));
  switch (answer) {
    case Answered(:final value):
      if (value.product != 'kung-food') return notKungFood;
      return (
        fit: ServerFit.judgeLevels(
          apiLevel: value.apiLevel,
          oldestAppLevel: value.oldestAppLevel,
        ),
        failure: null,
      );
    case NotReached(:final isCertificateUntrusted):
      return (
        fit: null,
        failure: isCertificateUntrusted
            ? ConnectUntrusted(server.host)
            : ConnectNotReached(server.host),
      );
    case Refused(:final problem):
      // A proxy's answer for a server that is down or busy.
      final isDown =
          problem.status >= 500 ||
          problem.status == 408 ||
          problem.status == 429;
      return isDown
          ? (fit: null, failure: ConnectNotReached(server.host))
          : notKungFood;
    case NotUnderstood():
      return notKungFood;
  }
}
