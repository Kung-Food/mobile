import 'package:flutter/widgets.dart';
import 'package:kung_food/domain/pan_reading.dart';
import 'package:kung_food/domain/pan_scaling.dart';
import 'package:kung_food/domain/scaling_result.dart';
import 'package:kung_food/features/recipe/recipe_page_words.dart';
import 'package:kung_food/features/recipe/scaling_buttons.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/ui/app_sheet.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:kung_food/ui/app_text_field.dart';

const _badPan = 'Write a pan as 9x13, 8 in square or 23 cm round.';

/// Opens the scaling from the pan the recipe names to the one there is.
void openToYourPanSheet(
  BuildContext context, {
  required String recipePan,
  required Future<void> Function(Rational factor) onScale,
}) {
  final result = ValueNotifier<ScalingResult>(const ScalingIdle());
  openAppSheet(
    context,
    title: 'To your pan',
    builder: (context) => _ToYourPan(recipePan, result),
    foot: (context) => ScalingButtons(result: result, onScale: onScale),
  );
}

class _ToYourPan extends StatefulWidget {
  const _ToYourPan(this.recipePan, this.result);

  final String recipePan;

  /// What the fields come to, for the buttons.
  final ValueNotifier<ScalingResult> result;

  @override
  State<_ToYourPan> createState() => _ToYourPanState();
}

class _ToYourPanState extends State<_ToYourPan> {
  late final TextEditingController _recipes = TextEditingController(
    text: widget.recipePan,
  );
  final TextEditingController _yours = TextEditingController();

  @override
  void dispose() {
    // The buttons that listen go with the sheet.
    widget.result.dispose();
    _recipes.dispose();
    _yours.dispose();
    super.dispose();
  }

  void _workOut() => setState(
    () => widget.result.value = computePanScaling(_recipes.text, _yours.text),
  );

  /// Says how a typed pan was read, null for one that does not read.
  String? _readBack(String typed) {
    final pan = readPan(typed);
    return pan == null ? null : describePan(pan);
  }

  bool _isUnread(String typed) =>
      typed.trim().isNotEmpty && readPan(typed) == null;

  @override
  Widget build(BuildContext context) {
    final result = widget.result.value;
    final isRecipesMissing =
        _recipes.text.trim().isEmpty && _yours.text.trim().isNotEmpty;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          label: "Recipe's pan",
          controller: _recipes,
          keyboardType: TextInputType.text,
          onChanged: (_) => _workOut(),
          help: _readBack(_recipes.text),
          error: _isUnread(_recipes.text) || isRecipesMissing ? _badPan : null,
        ),
        const SizedBox(height: 12),
        AppTextField(
          label: 'Your pan',
          controller: _yours,
          keyboardType: TextInputType.text,
          onChanged: (_) => _workOut(),
          help: _readBack(_yours.text),
          error: _isUnread(_yours.text)
              ? _badPan
              : result is ScalingOutOfRange
              ? describeOutOfRange()
              : null,
        ),
        if (result is ScalingReady) ...[
          const SizedBox(height: 12),
          Semantics(
            liveRegion: true,
            child: Text(
              'Scales the recipe by ${formatFactor(result.factor)}. Keep the '
              'oven temperature and check doneness early.',
              style: AppText.read(context).body,
            ),
          ),
        ],
      ],
    );
  }
}
