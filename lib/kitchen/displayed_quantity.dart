import 'package:kung_food/kitchen/count_names.dart';
import 'package:kung_food/kitchen/display_amount.dart';
import 'package:kung_food/kitchen/display_text.dart';
import 'package:kung_food/kitchen/quantity_kind.dart';

/// A quantity as shown. To taste has neither end, and only a range has [high].
class DisplayedQuantity {
  const DisplayedQuantity(this.kind, this.low, [this.high]);

  /// What is shown for a quantity that states no amount.
  const DisplayedQuantity.toTaste() : this(QuantityKind.toTaste, null);

  final QuantityKind kind;
  final DisplayAmount? low;
  final DisplayAmount? high;

  String get text => render();

  /// The text, with the noun after a count: singular above zero up to one,
  /// plural otherwise.
  String render([CountNames? names]) => DisplayText.render(this, names);
}
