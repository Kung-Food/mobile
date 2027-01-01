import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kung_food/domain/server_address.dart';
import 'package:kung_food/features/shared/server_words.dart';
import 'package:kung_food/features/shared/signing_in.dart';
import 'package:kung_food/ui/app_notice.dart';
import 'package:kung_food/ui/app_toasts.dart';

/// Says that a sign-in has ended, and offers to sign in again.
class SignedOutNotice extends ConsumerWidget {
  const SignedOutNotice(this.server, {super.key});

  final ServerAddress server;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppNotice(
    describeSignedOut(server),
    actionLabel: 'Sign in',
    onAction: () async {
      final signingIn = ref.read(signingInProvider.notifier);
      // Taken now: signing in takes this notice away.
      final toasts = AppToasts.of(context);
      final outcome = await signingIn.connectTo(
        server,
        isWanted: () => context.mounted,
      );
      final words = describeConnectOutcome(outcome);
      if (words != null) toasts.fail(words);
    },
  );
}
