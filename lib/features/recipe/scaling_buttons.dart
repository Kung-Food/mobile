import 'package:flutter/widgets.dart';
import 'package:kung_food/domain/scaling_result.dart';
import 'package:kung_food/features/recipe/recipe_page_words.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/ui/app_button.dart';
import 'package:kung_food/ui/app_button_variant.dart';

/// The buttons that apply what a sheet has worked out, with a rounder factor
/// beside it when there is one.
class ScalingButtons extends StatelessWidget {
  const ScalingButtons({
    required this.result,
    required this.onScale,
    super.key,
  });

  final ValueNotifier<ScalingResult> result;
  final Future<void> Function(Rational factor) onScale;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: result,
    builder: (context, result, _) {
      Future<void> apply(Rational factor) async {
        final chosen = onScale(factor);
        await Navigator.of(context).maybePop();
        await chosen;
      }

      final ready = result is ScalingReady ? result : null;
      final offer = ready?.offer;
      return Wrap(
        alignment: WrapAlignment.end,
        spacing: 8,
        runSpacing: 8,
        children: [
          if (offer != null)
            AppButton(
              label: 'Round to ${formatMultiplier(offer)}',
              variant: AppButtonVariant.secondary,
              onTap: () => apply(offer),
            ),
          AppButton(
            label: offer == null ? 'Scale' : 'Scale exactly',
            onTap: ready == null ? null : () => apply(ready.factor),
          ),
        ],
      );
    },
  );
}
