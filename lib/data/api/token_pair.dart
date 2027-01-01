/// The tokens of one sign-in.
class TokenPair {
  const TokenPair({
    required this.access,
    required this.refresh,
    required this.expiresAt,
  });

  /// A token with less than this left is renewed before it is sent.
  static const _margin = Duration(minutes: 1);

  final String access;
  final String refresh;

  /// When [access] ends.
  final DateTime expiresAt;

  /// Says whether [access] has too little left at [now] to be sent.
  bool isEnding(DateTime now) => expiresAt.difference(now) < _margin;
}
