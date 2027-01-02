/// Where a recipe came from, when its page says so.
sealed class RecipeSource {
  const RecipeSource();
}

/// Imported from a web page.
final class PageSource extends RecipeSource {
  const PageSource(this.url);

  final Uri url;
}

/// Saved by an assistant through an access token.
final class AssistantSource extends RecipeSource {
  const AssistantSource(this.tokenName, {this.url});

  /// Empty when the server gives none.
  final String tokenName;

  final Uri? url;
}

/// Imported from a file of Google Drive.
final class DriveSource extends RecipeSource {
  const DriveSource(this.fileName, this.url);

  final String fileName;
  final Uri url;
}
