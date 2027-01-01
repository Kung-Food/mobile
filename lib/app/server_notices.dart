import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kung_food/features/shared/kitchen_list.dart';
import 'package:kung_food/features/shared/server_words.dart';
import 'package:kung_food/features/shared/signed_out_notice.dart';
import 'package:kung_food/ui/app_notice.dart';

/// Names each server that needs an update or a new sign-in, above the tab bar.
class ServerNotices extends ConsumerWidget {
  const ServerNotices({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(kitchenListProvider).value?.accounts ?? const [];
    final updates = {
      for (final account in accounts)
        ?describeServerFit(account.fit, account.server),
    };
    final notices = [
      for (final words in updates) AppNotice(words),
      for (final account in accounts)
        if (account.isSignedOut) SignedOutNotice(account.server),
    ];
    if (notices.isEmpty) return const SizedBox.shrink();
    // Very large text must leave the page some room.
    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.4,
      ),
      child: SingleChildScrollView(
        primary: false,
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final notice in notices)
              Padding(padding: const EdgeInsets.only(top: 8), child: notice),
          ],
        ),
      ),
    );
  }
}
