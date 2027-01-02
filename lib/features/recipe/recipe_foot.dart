import 'package:flutter/widgets.dart';
import 'package:kung_food/domain/recipe.dart';
import 'package:kung_food/domain/recipe_source.dart';
import 'package:kung_food/features/recipe/recipe_page_words.dart';
import 'package:kung_food/ui/app_link.dart';
import 'package:kung_food/ui/app_tag.dart';
import 'package:kung_food/ui/app_text.dart';

/// Where a recipe is from, its cookbooks and its tags.
class RecipeFoot extends StatelessWidget {
  const RecipeFoot({
    required this.recipe,
    required this.cookbooks,
    required this.onOpenLink,
    super.key,
  });

  final Recipe recipe;
  final List<String> cookbooks;
  final Future<void> Function(Uri address) onOpenLink;

  @override
  Widget build(BuildContext context) {
    final text = AppText.read(context);
    Widget buildWords(String words) => Text(words, style: text.muted);
    Widget buildLink(String label, Uri url) =>
        AppLink(label: label, onTap: () => onOpenLink(url));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 24),
        ...switch (recipe.source) {
          null => const <Widget>[],
          PageSource(:final url) => [
            buildWords('Imported from'),
            buildLink(url.host, url),
          ],
          AssistantSource(:final tokenName, :final url) => [
            buildWords(describeAssistant(tokenName, hasUrl: url != null)),
            if (url != null) buildLink(url.host, url),
          ],
          DriveSource(:final fileName, :final url) => [
            buildWords('Imported from Google Drive: $fileName'),
            buildLink('Open in Drive', url),
          ],
        },
        if (recipe.copiedFrom case final household?)
          buildWords('Copied from $household'),
        if (cookbooks.isNotEmpty) buildWords(describeCookbooks(cookbooks)),
        if (recipe.tags.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [for (final tag in recipe.tags) AppTag(tag)],
            ),
          ),
      ],
    );
  }
}
