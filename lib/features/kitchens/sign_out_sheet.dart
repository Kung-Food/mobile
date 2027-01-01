import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kung_food/domain/account.dart';
import 'package:kung_food/domain/sign_out_outcome.dart';
import 'package:kung_food/features/kitchens/kitchen_actions.dart';
import 'package:kung_food/ui/app_button.dart';
import 'package:kung_food/ui/app_button_variant.dart';
import 'package:kung_food/ui/app_sheet.dart';
import 'package:kung_food/ui/app_toasts.dart';

/// Asks in a sheet whether to sign out of an account.
void openSignOutSheet(BuildContext context, Account account) => openAppSheet(
  context,
  title: 'Sign out of ${account.server.host}?',
  description: 'Its kitchens leave this phone.',
  builder: (context) => const SizedBox.shrink(),
  foot: (context) => _SignOutButton(account),
);

class _SignOutButton extends ConsumerWidget {
  const _SignOutButton(this.account);

  final Account account;

  @override
  Widget build(BuildContext context, WidgetRef ref) => AppButton(
    label: 'Sign out',
    variant: AppButtonVariant.danger,
    fullWidth: true,
    onTap: () async {
      final actions = ref.read(kitchenActionsProvider.notifier);
      final toasts = AppToasts.of(context);
      final outcome = await actions.signOut(account.server, account.id);
      if (context.mounted) unawaited(Navigator.of(context).maybePop());
      switch (outcome) {
        case SignedOut():
          break;
        case SignedOutHereOnly(:final host):
          toasts.say(
            'Signed out. $host could not be reached, so this phone is still '
            'listed on your account page.',
          );
      }
    },
  );
}
