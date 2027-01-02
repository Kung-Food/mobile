/// What was noted at a cook.
class CookNote {
  const CookNote({required this.text, required this.cookedOn});

  final String text;

  /// The day, at midnight UTC.
  final DateTime cookedOn;
}
