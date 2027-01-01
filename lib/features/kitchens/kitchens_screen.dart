import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kung_food/domain/account.dart';
import 'package:kung_food/domain/household.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/domain/kitchen_list.dart';
import 'package:kung_food/features/kitchens/kitchen_actions.dart';
import 'package:kung_food/features/kitchens/sign_out_sheet.dart';
import 'package:kung_food/features/shared/kitchen_list.dart';
import 'package:kung_food/features/shared/server_words.dart';
import 'package:kung_food/features/shared/signed_out_notice.dart';
import 'package:kung_food/ui/app_button.dart';
import 'package:kung_food/ui/app_button_variant.dart';
import 'package:kung_food/ui/app_notice.dart';
import 'package:kung_food/ui/app_page.dart';
import 'package:kung_food/ui/app_row.dart';
import 'package:kung_food/ui/app_tap.dart';
import 'package:kung_food/ui/app_text.dart';

/// Lists every account with its kitchens, to switch, sign out or add.
class KitchensScreen extends ConsumerWidget {
  const KitchensScreen({required this.onAddServer, this.onChosen, super.key});

  final VoidCallback onAddServer;

  /// Leaves the screen, when it was opened over a kitchen.
  final VoidCallback? onChosen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(kitchenListProvider).value ?? const KitchenList();
    return AppPage(
      title: 'Kitchens',
      children: [
        for (final account in list.accounts)
          ..._buildAccount(context, ref, list, account),
        const SizedBox(height: 24),
        AppButton(
          label: 'Add a server',
          variant: AppButtonVariant.secondary,
          fullWidth: true,
          onTap: () async => onAddServer(),
        ),
      ],
    );
  }

  /// Builds the heading of an account, its kitchens and what can be done.
  List<Widget> _buildAccount(
    BuildContext context,
    WidgetRef ref,
    KitchenList list,
    Account account,
  ) {
    final text = AppText.read(context);
    return [
      const SizedBox(height: 16),
      Semantics(
        header: true,
        child: Text(account.server.host, style: text.section),
      ),
      Text(account.email, style: text.muted),
      if (describeServerFit(account.fit, account.server) case final words?)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: AppNotice(words),
        ),
      if (account.isSignedOut)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: SignedOutNotice(account.server),
        ),
      for (final household in account.households)
        _buildKitchen(context, ref, list, account, household),
      const SizedBox(height: 8),
      Align(
        alignment: AlignmentDirectional.centerStart,
        child: AppButton(
          label: 'Sign out',
          variant: AppButtonVariant.quiet,
          onTap: () async => openSignOutSheet(context, account),
        ),
      ),
    ];
  }

  Widget _buildKitchen(
    BuildContext context,
    WidgetRef ref,
    KitchenList list,
    Account account,
    Household household,
  ) {
    final kitchen = Kitchen(
      server: account.server,
      accountId: account.id,
      householdId: household.id,
    );
    return AppTap(
      key: ValueKey(kitchen),
      onTap: household.isSuspended
          ? null
          : () async {
              final actions = ref.read(kitchenActionsProvider.notifier);
              await actions.openKitchen(kitchen);
              if (context.mounted) onChosen?.call();
            },
      builder: (context, run, {required isSpinning}) => AppRow(
        title: household.name,
        isChosen: list.open == kitchen,
        trailing: household.isSuspended ? const Text('Suspended') : null,
        onOpen: run,
      ),
    );
  }
}
