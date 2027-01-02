import 'package:flutter/widgets.dart';
import 'package:kung_food/domain/step_group.dart';
import 'package:kung_food/ui/app_linked_text.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_text.dart';

/// The steps of a recipe, numbered through all its groups. An ingredient a
/// step names is underlined, and a tap on it is told.
class StepList extends StatelessWidget {
  const StepList({required this.groups, required this.onOpenLine, super.key});

  final List<StepGroup> groups;
  final ValueChanged<String> onOpenLine;

  @override
  Widget build(BuildContext context) {
    final text = AppText.read(context);
    var number = 0;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final group in groups) ...[
          if (group.name case final name? when name.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 16),
              child: Semantics(
                header: true,
                child: Text(name, style: text.section),
              ),
            ),
          for (final step in group.steps)
            Padding(
              padding: const EdgeInsets.only(top: 20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 44),
                    child: Text(
                      '${++number}',
                      textScaler: MediaQuery.textScalerOf(context)
                          .clamp(maxScaleFactor: 2),
                      style: text.title.copyWith(
                        color: AppLook.readColors(context).link,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: AppLinkedText(
                      pieces: [
                        for (final piece in step.pieces)
                          (
                            piece.text,
                            switch (piece.lineId) {
                              null => null,
                              final lineId => () => onOpenLine(lineId),
                            },
                          ),
                      ],
                      style: text.body.copyWith(fontSize: 17),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ],
    );
  }
}
