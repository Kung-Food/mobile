/// How a food's amount behaves when a recipe is scaled.
enum ScaleMode {
  /// Scales in proportion and is shown as usual.
  linear,

  /// Cannot be split: a count that scales to a fraction shows the whole numbers
  /// around it.
  discrete,

  /// Seasoning: shown in full, with a note to taste and adjust when scaled up.
  sublinear,

  /// Does not grow with the recipe: shown as written, noted as not scaled.
  fixed,

  /// Left to the cook: to taste whenever the recipe is scaled.
  toTaste,
}
