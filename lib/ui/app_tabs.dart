import 'dart:ui';

import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// Names of the parts of a page, one of them shown. They scroll sideways when
/// they do not fit.
class AppTabs extends StatelessWidget {
  const AppTabs({
    required this.labels,
    required this.current,
    required this.onSelect,
    super.key,
  });

  final List<String> labels;
  final int current;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.readColors(context);
    final text = AppText.read(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.ground,
        border: Border(bottom: BorderSide(color: colors.line)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Semantics(
            role: SemanticsRole.tabBar,
            container: true,
            explicitChildNodes: true,
            child: Row(
              children: [
                for (final (at, label) in labels.indexed)
                  Semantics(
                    role: SemanticsRole.tab,
                    container: true,
                    selected: at == current,
                    label: label,
                    onTap: () => onSelect(at),
                    excludeSemantics: true,
                    child: InkWell(
                      onTap: () => onSelect(at),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              width: 3,
                              color: at == current
                                  ? colors.link
                                  : const Color(0x00000000),
                            ),
                          ),
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: 48,
                            minWidth: 48,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 12,
                            ),
                            child: Text(
                              label,
                              style: at == current
                                  ? text.strongBody
                                  : text.body.copyWith(color: colors.muted),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
