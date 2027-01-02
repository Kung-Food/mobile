import 'dart:math';

import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_icon_button.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// A number with a step down and up, which can also be typed in.
class AppStepper extends StatefulWidget {
  const AppStepper({
    required this.label,
    required this.unit,
    required this.value,
    required this.onFewer,
    required this.onMore,
    required this.onTyped,
    required this.onEntered,
    this.trailing,
    this.trailingWidth = 0,
    super.key,
  });

  /// The field's name, such as "Servings".
  final String label;

  /// What is counted, shown after the number.
  final String unit;

  final String value;

  /// Null turns the button off.
  final Future<void> Function()? onFewer;
  final Future<void> Function()? onMore;

  /// Called with the text at each key.
  final ValueChanged<String> onTyped;

  /// Called with typed text when the field is left or done is pressed. The
  /// field then shows [value] again.
  final ValueChanged<String> onEntered;

  /// What stands level with the box, which then takes the room that is left.
  /// It goes under where it does not fit beside.
  final Widget? trailing;

  /// How wide [trailing] is, to tell whether it fits.
  final double trailingWidth;

  @override
  State<AppStepper> createState() => _AppStepperState();
}

class _AppStepperState extends State<AppStepper> {
  /// What the two steps and the edge take.
  static const _stepsWidth = 48.0 + 48 + 2;
  static const _leastFieldWidth = 48.0;
  static const _gap = 8.0;
  static const _leastNumberWidth = 20.0;

  late final TextEditingController _typed = TextEditingController(
    text: widget.value,
  );
  late final FocusNode _focus = FocusNode()..addListener(_followFocus);
  bool _isTyped = false;

  @override
  void didUpdateWidget(AppStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    // What is being typed may already stand for the new value.
    if (oldWidget.value != widget.value && _typed.text != widget.value) {
      _showValue();
    }
  }

  @override
  void dispose() {
    _focus.dispose();
    _typed.dispose();
    super.dispose();
  }

  void _showValue() {
    _isTyped = false;
    _typed.value = TextEditingValue(
      text: widget.value,
      selection: TextSelection.collapsed(offset: widget.value.length),
    );
  }

  void _followFocus() {
    if (!_focus.hasFocus) _enterTyped();
  }

  /// Passes on what was typed, once, and shows the value that came of it.
  void _enterTyped() {
    if (!_isTyped) return;
    _isTyped = false;
    widget.onEntered(_typed.text);
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        if (mounted && !_isTyped) _showValue();
      })
      ..scheduleFrame();
  }

  /// Takes a step, which drops text that was not yet passed on.
  Future<void> _takeStep(Future<void> Function() step) {
    _showValue();
    return step();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.readColors(context);
    final text = AppText.read(context);
    final name = widget.label.toLowerCase();
    Widget buildField({required bool hasUnit}) => IntrinsicWidth(
      child: ConstrainedBox(
        constraints: const BoxConstraints(minWidth: _leastFieldWidth),
        child: Semantics(
          label: widget.label,
          child: TextField(
            controller: _typed,
            focusNode: _focus,
            onChanged: (typed) {
              _isTyped = true;
              widget.onTyped(typed);
            },
            onSubmitted: (_) => _enterTyped(),
            onTapOutside: (_) => _focus.unfocus(),
            // The number pads of an iPhone have neither done nor a slash.
            keyboardType: const TextInputType.numberWithOptions(
              signed: true,
              decimal: true,
            ),
            textInputAction: TextInputAction.done,
            textAlign: hasUnit ? TextAlign.end : TextAlign.center,
            autocorrect: false,
            enableSuggestions: false,
            style: text.strongBody,
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 14),
              // In the field, so that a tap on it is one on the number.
              suffix: hasUnit
                  ? ExcludeSemantics(
                      child: Padding(
                        padding: const EdgeInsetsDirectional.only(start: 4),
                        child: Text(
                          widget.unit,
                          style: text.strongBody,
                          maxLines: 1,
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        ),
      ),
    );
    Widget buildStep(
      AppIcon icon,
      String label,
      Future<void> Function()? step,
    ) => AppIconButton(
      icon: icon,
      label: label,
      onTap: step == null ? null : () => _takeStep(step),
    );
    Widget buildBox({required bool hasUnit}) => TextFieldTapRegion(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.edge),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.all(1),
          child: Row(
            mainAxisSize: widget.trailing == null
                ? MainAxisSize.min
                : MainAxisSize.max,
            children: [
              buildStep(AppIcon.remove, 'Fewer $name', widget.onFewer),
              Flexible(
                fit: widget.trailing == null ? FlexFit.loose : FlexFit.tight,
                child: Center(
                  widthFactor: 1,
                  child: buildField(hasUnit: hasUnit),
                ),
              ),
              buildStep(AppIcon.add, 'More $name', widget.onMore),
            ],
          ),
        ),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final (numberWidth, unitWidth) = _measureWords(context);
        final trailing = widget.trailing;
        final isBeside =
            trailing != null &&
            constraints.maxWidth >=
                _stepsWidth +
                    max(_leastFieldWidth, numberWidth) +
                    _gap +
                    widget.trailingWidth;
        final boxWidth = isBeside
            ? constraints.maxWidth - _gap - widget.trailingWidth
            : constraints.maxWidth;
        // The 4 is between the number and the unit.
        final hasUnit = boxWidth >= _stepsWidth + numberWidth + 4 + unitWidth;
        final box = buildBox(hasUnit: hasUnit);
        // The box stays the first of the row, so that the field keeps its
        // focus when what is beside it moves.
        final row = Row(
          mainAxisSize: trailing == null ? MainAxisSize.min : MainAxisSize.max,
          children: [
            Flexible(
              fit: trailing == null ? FlexFit.loose : FlexFit.tight,
              child: box,
            ),
            if (isBeside) ...[const SizedBox(width: _gap), trailing],
          ],
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            row,
            if (!hasUnit)
              ExcludeSemantics(
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: trailing == null ? 0 : boxWidth,
                    maxWidth: boxWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      widget.unit,
                      style: text.muted,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ),
            if (!isBeside && trailing != null) ...[
              const SizedBox(height: _gap),
              trailing,
            ],
          ],
        );
      },
    );
  }

  /// Gives how wide the number with its cursor is, and the unit.
  (double, double) _measureWords(BuildContext context) {
    double measure(String words) {
      final painter = TextPainter(
        text: TextSpan(text: words, style: AppText.read(context).strongBody),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
        maxLines: 1,
      )..layout();
      final width = painter.width;
      painter.dispose();
      return width;
    }

    return (
      max(_leastNumberWidth, measure(widget.value) + 4),
      measure(widget.unit),
    );
  }
}
