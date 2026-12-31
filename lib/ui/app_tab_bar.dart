import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:kung_food/ui/app_icon.dart';
import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:kung_food/ui/app_toasts.dart';
import 'package:kung_food/ui/generated/app_colors.dart';
import 'package:material_ui/material_ui.dart';

/// The green bar of the tabs, with the current one as a light pill. The
/// messages of the app stay above it.
class AppTabBar extends StatelessWidget {
  const AppTabBar({
    required this.tabs,
    required this.current,
    required this.onSelect,
    super.key,
  });

  final List<({AppIcon icon, String label})> tabs;
  final int current;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final toasts = AppToasts.of(context);
    // The height follows the text size and the phone, so it is read after
    // each layout.
    MediaQuery.of(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) toasts.reserveBottom(context.size!.height);
    });
    final colors = AppLook.readColors(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: AppLook.styleBottom(Brightness.dark),
      child: Material(
        color: colors.bar,
        child: SafeArea(
          top: false,
          minimum: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
            child: MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.3,
              child: Semantics(
                container: true,
                explicitChildNodes: true,
                role: SemanticsRole.tabBar,
                child: Row(
                  children: [
                    for (final (index, tab) in tabs.indexed)
                      Expanded(child: _buildTab(colors, index, tab)),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Builds one tab: its icon over its label.
  Widget _buildTab(
    AppColors colors,
    int index,
    ({AppIcon icon, String label}) tab,
  ) {
    final isCurrent = index == current;
    final ink = isCurrent ? colors.barCurrentInk : colors.barInk;
    return MergeSemantics(
      child: Semantics(
        role: SemanticsRole.tab,
        // iOS says nothing of the role, only that this is a button.
        button: true,
        selected: isCurrent,
        child: Material(
          color: isCurrent ? colors.barCurrent : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: () => onSelect(index),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(tab.icon.data, size: 22, color: ink),
                    const SizedBox(height: 4),
                    // Shrinks a label that is wider than its tab.
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        tab.label,
                        style: AppText(colors).strongBody
                            .copyWith(fontSize: 12, color: ink),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
