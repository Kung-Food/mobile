import 'package:kung_food/ui/app_look.dart';
import 'package:kung_food/ui/app_text.dart';
import 'package:material_ui/material_ui.dart';

/// A row of a list with a picture, a name, small lines and small marks, read
/// by a screen reader as one button.
class AppPictureRow extends StatelessWidget {
  const AppPictureRow({
    required this.title,
    required this.picture,
    required this.onOpen,
    this.lines = const [],
    this.marks = const [],
    super.key,
  });

  final String title;
  final Widget picture;
  final List<String> lines;
  final List<Widget> marks;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final colors = AppLook.readColors(context);
    final text = AppText.read(context);
    // Very large text leaves no room for whole words beside the picture.
    final isLarge = MediaQuery.textScalerOf(context).scale(10) >= 15;
    final image = ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(width: 96, height: 76, child: picture),
    );
    final words = Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: text.rowTitle,
          maxLines: isLarge ? null : 2,
          overflow: isLarge ? null : TextOverflow.ellipsis,
        ),
        for (final line in lines)
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Text(line, style: text.muted),
          ),
        if (marks.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Wrap(spacing: 14, runSpacing: 6, children: marks),
          ),
      ],
    );
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onOpen,
            child: DecoratedBox(
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: colors.line)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: isLarge
                    ? Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [image, const SizedBox(height: 8), words],
                      )
                    : Row(
                        children: [
                          image,
                          const SizedBox(width: 14),
                          Expanded(child: words),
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
