import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kung_food/app/open_kitchens.dart';
import 'package:kung_food/app/open_page.dart';
import 'package:kung_food/app/placeholder_page.dart';
import 'package:kung_food/app/shell_tab.dart';
import 'package:kung_food/domain/kitchen.dart';
import 'package:kung_food/features/gallery/gallery_screen.dart';
import 'package:kung_food/features/shared/kitchen_list.dart';
import 'package:kung_food/ui/app_avatar_button.dart';
import 'package:kung_food/ui/app_row.dart';
import 'package:kung_food/ui/app_text.dart';

/// The first page of Tonight: the household's name, and the way to the other
/// kitchens.
class TonightPage extends ConsumerWidget {
  const TonightPage({required this.kitchen, super.key});

  final Kitchen kitchen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final list = ref.watch(kitchenListProvider).value;
    final name = list?.findHousehold(kitchen)?.name ?? '';
    return PlaceholderPage(
      title: ShellTab.tonight.title,
      actions: [
        AppAvatarButton(
          name: name,
          label: 'Kitchens',
          onOpen: () => openKitchens(context),
        ),
      ],
      lead: Text(name, style: AppText.read(context).section),
      children: [
        if (!kReleaseMode) ...[
          const SizedBox(height: 16),
          AppRow(
            title: 'Gallery',
            onOpen: () => openPage(context, (_) => const GalleryScreen()),
          ),
        ],
      ],
    );
  }
}
