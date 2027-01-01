import 'package:kung_food/domain/connect_outcome.dart';
import 'package:kung_food/domain/server_address.dart';
import 'package:kung_food/domain/server_fit.dart';

/// Says why connecting did not sign in; null when there is nothing to say.
String? describeConnectOutcome(ConnectOutcome outcome) => switch (outcome) {
  ConnectSignedIn() || ConnectCancelled() => null,
  ConnectNotHttps() => 'Only https addresses work.',
  ConnectNotAnAddress() => 'That is not a server address.',
  ConnectNotReached(:final host) =>
    'Could not reach $host. Check the address and your connection.',
  ConnectUntrusted(:final host) =>
    'This phone does not trust the certificate of $host.',
  ConnectNotKungFood(:final host) =>
    '$host is not a Kung Food server, or is too old for this app.',
  ConnectServerTooOld(:final host) => _describeServerTooOld(host),
  ConnectAppTooOld(:final host) => _describeAppTooOld(host),
  ConnectDidNotFinish() => 'The sign-in did not finish. Try again.',
};

/// Says which update a listed server waits for; null when it works.
String? describeServerFit(ServerFit fit, ServerAddress server) => switch (fit) {
  ServerFit.works => null,
  ServerFit.serverTooOld => _describeServerTooOld(server.host),
  ServerFit.appTooOld => _describeAppTooOld(server.host),
};

/// Says that the sign-in to a server has ended.
String describeSignedOut(ServerAddress server) =>
    'You are signed out of ${server.host}.';

String _describeServerTooOld(String host) =>
    '$host needs an update before this app can use it.';

String _describeAppTooOld(String host) =>
    'Update the Kung Food app to use $host.';
