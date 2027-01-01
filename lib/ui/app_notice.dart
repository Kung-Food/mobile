import 'package:kung_food/ui/app_button.dart';
import 'package:kung_food/ui/app_button_variant.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Something that stays said until it is no longer so, with what can be done
/// about it.
class AppNotice extends StatelessWidget {
  const AppNotice(this.words, {this.actionLabel, this.onAction, super.key});

  final String words;
  final String? actionLabel;
  final Future<void> Function()? onAction;

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.readColors(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.badBg,
        border: Border.all(color: colors.badLine),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Semantics(
              container: true,
              liveRegion: true,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(AppIcon.warning.data, color: colors.badInk),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      words,
                      style: AppText.read(context).body
                          .copyWith(color: colors.badInk),
                    ),
                  ),
                ],
              ),
            ),
            if (actionLabel case final actionLabel?) ...[
              const SizedBox(height: 8),
              AppButton(
                label: actionLabel,
                variant: AppButtonVariant.secondary,
                onTap: onAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
