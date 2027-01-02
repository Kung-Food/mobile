import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_tap.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// A box to tick with its words, which a tap on either changes.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    required this.label,
    required this.isChosen,
    required this.onChanged,
    super.key,
  });

  final String label;
  final bool isChosen;
  final Future<void> Function(bool isChosen) onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.readColors(context);
    return AppTap(
      onTap: () => onChanged(!isChosen),
      builder: (context, run, {required isSpinning}) => MergeSemantics(
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: run,
            borderRadius: BorderRadius.circular(10),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: isChosen,
                      onChanged: run == null ? null : (_) => run(),
                      side: BorderSide(color: colors.lineStrong, width: 1.5),
                      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(label, style: AppText.read(context).strongBody),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
