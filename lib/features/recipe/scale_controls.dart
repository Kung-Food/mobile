import 'dart:async';

import 'package:flutter/widgets.dart';
import 'package:kung_food/domain/amount_view.dart';
import 'package:kung_food/domain/recipe_yield.dart';
import 'package:kung_food/domain/servings.dart';
import 'package:kung_food/features/recipe/recipe_page_words.dart';
import 'package:kung_food/features/shared/failure_report.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/servings_scale.dart';
import 'package:kung_food/ui/app_button.dart';
import 'package:kung_food/ui/app_button_variant.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_icon_button.dart';
import 'package:kung_food/ui/app_link.dart';
import 'package:kung_food/ui/app_stepper.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:kung_food/ui/app_toasts.dart';

/// The servings or the "Scale" button, the units and the other ways to scale,
/// with what the scale is when it is not 1.
class ScaleControls extends StatelessWidget {
  const ScaleControls({
    required this.recipeYield,
    required this.factor,
    required this.view,
    required this.onScale,
    required this.onOpenUnits,
    required this.onOpenScales,
    super.key,
  });

  final RecipeYield? recipeYield;
  final Rational factor;
  final AmountView view;
  final Future<void> Function(Rational factor) onScale;
  final VoidCallback onOpenUnits;
  final VoidCallback onOpenScales;

  @override
  Widget build(BuildContext context) {
    final text = AppText.read(context);
    final base = recipeYield?.amount;
    final units = AppButton(
      label: describeView(view),
      readAs: 'Units, ${describeView(view)}',
      variant: AppButtonVariant.secondary,
      trailingIcon: AppIcon.expand,
      onTap: () async => onOpenUnits(),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (base == null)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              AppButton(
                label: 'Scale',
                variant: AppButtonVariant.secondary,
                trailingIcon: AppIcon.expand,
                onTap: () async => onOpenScales(),
              ),
              units,
            ],
          )
        else
          _buildStepper(
            context,
            recipeYield!,
            base,
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 8,
              children: [
                units,
                AppIconButton(
                  icon: AppIcon.more,
                  label: 'More ways to scale',
                  onTap: () async => onOpenScales(),
                ),
              ],
            ),
            // The units, the gap and "…".
            trailingWidth:
                AppButton.measureWidth(context, describeView(view)) + 8 + 48,
          ),
        if (factor != Rational.one)
          Wrap(
            spacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                '${formatFactor(factor)} ·',
                semanticsLabel: 'Scaled by ${formatFactor(factor)}',
                style: text.muted,
              ),
              AppLink(label: 'Reset', onTap: () => onScale(Rational.one)),
            ],
          ),
      ],
    );
  }

  Widget _buildStepper(
    BuildContext context,
    RecipeYield recipeYield,
    Rational base, {
    required Widget trailing,
    required double trailingWidth,
  }) {
    final servings = base * factor;
    Future<void> scaleTo(Rational wanted) =>
        onScale(ServingsScale.calculateFactor(base, wanted));
    // A later key must not wait for the write of an earlier one.
    void scaleToTyped(String typed) {
      final wanted = readServings(typed);
      if (wanted == null) return;
      final toasts = AppToasts.of(context);
      unawaited(
        reportFailure(
          scaleTo(wanted),
          doing: 'while keeping a scale',
          onFailed: () => toasts.fail(AppToasts.didNotWork),
        ),
      );
    }

    Future<void> Function()? takeStep(Rational? to) =>
        to == null ? null : () => scaleTo(to);

    return AppStepper(
      label: describeServingsLabel(recipeYield),
      unit: describeServingsUnit(recipeYield, servings),
      value: formatServingsInput(servings),
      onFewer: takeStep(stepServings(servings, -1)),
      onMore: takeStep(stepServings(servings, 1)),
      onTyped: (typed) {
        if (_isWholeNumber(typed)) scaleToTyped(typed);
      },
      onEntered: scaleToTyped,
      trailing: trailing,
      trailingWidth: trailingWidth,
    );
  }

  bool _isWholeNumber(String typed) => RegExp(r'^\d+$').hasMatch(typed.trim());
}
