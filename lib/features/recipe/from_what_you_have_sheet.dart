import 'package:flutter/widgets.dart';
import 'package:kung_food/domain/anchor_scaling.dart';
import 'package:kung_food/domain/recipe_line.dart';
import 'package:kung_food/domain/scaling_result.dart';
import 'package:kung_food/domain/weight_bridge.dart';
import 'package:kung_food/features/recipe/recipe_page_words.dart';
import 'package:kung_food/features/recipe/scaling_buttons.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/unit.dart';
import 'package:kung_food/ui/app_chip.dart';
import 'package:kung_food/ui/app_link.dart';
import 'package:kung_food/ui/app_row.dart';
import 'package:kung_food/ui/app_sheet.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:kung_food/ui/app_text_field.dart';

/// Opens the scaling by what there is of one of [lines].
void openFromWhatYouHaveSheet(
  BuildContext context, {
  required List<RecipeLine> lines,
  required Future<void> Function(Rational factor) onScale,
}) {
  final result = ValueNotifier<ScalingResult>(const ScalingIdle());
  openAppSheet(
    context,
    title: 'From what you have',
    builder: (context) => _FromWhatYouHave(lines, result),
    foot: (context) => ScalingButtons(result: result, onScale: onScale),
  );
}

class _FromWhatYouHave extends StatefulWidget {
  const _FromWhatYouHave(this.lines, this.result);

  final List<RecipeLine> lines;

  /// What the fields come to, for the buttons.
  final ValueNotifier<ScalingResult> result;

  @override
  State<_FromWhatYouHave> createState() => _FromWhatYouHaveState();
}

class _FromWhatYouHaveState extends State<_FromWhatYouHave> {
  final TextEditingController _amount = TextEditingController();
  final TextEditingController _each = TextEditingController();
  RecipeLine? _line;
  Unit? _unit;

  @override
  void dispose() {
    // The buttons that listen go with the sheet.
    widget.result.dispose();
    _amount.dispose();
    _each.dispose();
    super.dispose();
  }

  /// Shows the fields for a line, or the lines again.
  void _chooseLine(RecipeLine? line) {
    _amount.clear();
    _each.clear();
    setState(() {
      _line = line;
      _unit = line?.quantity?.unit;
    });
    _workOut();
  }

  void _chooseUnit(Unit? unit) {
    _each.clear();
    setState(() => _unit = unit);
    _workOut();
  }

  void _workOut() {
    final line = _line;
    setState(
      () => widget.result.value = line == null
          ? const ScalingIdle()
          : computeAnchorScaling(line, _amount.text, _unit, _each.text),
    );
  }

  @override
  Widget build(BuildContext context) {
    final line = _line;
    if (line == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final line in widget.lines)
            AppRow(
              title: describeWrittenAmountLine(line),
              onOpen: () => _chooseLine(line),
            ),
        ],
      );
    }
    const numbers = TextInputType.numberWithOptions(
      signed: true,
      decimal: true,
    );
    final text = AppText.read(context);
    final result = widget.result.value;
    final bridge = findWeightBridge(line, _unit);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: AppLink(
            label: 'Back to the ingredients',
            onTap: () async => _chooseLine(null),
          ),
        ),
        Text(describeWrittenAmountLine(line), style: text.strongBody),
        const SizedBox(height: 12),
        AppTextField(
          label: 'Amount you have',
          controller: _amount,
          keyboardType: numbers,
          onChanged: (_) => _workOut(),
          error: switch (result) {
            ScalingInvalid() =>
              'Enter an amount above zero, such as 2.3 or 1 1/2.',
            ScalingOutOfRange() => describeOutOfRange(),
            _ => null,
          },
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          children: [
            for (final unit in listUnitChoices(line.quantity!))
              AppChip(
                label: describeUnitChoice(unit),
                isChosen: unit == _unit,
                onTap: () async => _chooseUnit(unit),
              ),
          ],
        ),
        if (bridge case AskedWeightBridge(:final per)) ...[
          const SizedBox(height: 12),
          AppTextField(
            label: describeEachWeight(per),
            controller: _each,
            keyboardType: numbers,
            onChanged: (_) => _workOut(),
            help: 'In ${describeUnitChoice(_unit)}.',
            error: result is ScalingInvalidEach
                ? 'Enter a weight above zero, such as 8 or 1/2.'
                : null,
          ),
        ],
        if (result is ScalingReady) ...[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(
              describeScaling(result.factor, bridge),
              style: text.body,
            ),
          ),
        ],
      ],
    );
  }
}
