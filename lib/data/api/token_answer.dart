import 'package:kung_food/data/api/token_pair.dart';

/// What came of asking a server's token endpoint.
sealed class TokenAnswer {
  const TokenAnswer();
}

/// A new pair of tokens.
final class TokensGiven extends TokenAnswer {
  const TokensGiven(this.tokens);

  final TokenPair tokens;
}

/// `invalid_grant`: what was presented will never work again.
final class GrantRefused extends TokenAnswer {
  const GrantRefused();
}

/// Anything else, such as no signal, a 5xx or a page of another server.
final class TokensNotGiven extends TokenAnswer {
  const TokensNotGiven();
}
