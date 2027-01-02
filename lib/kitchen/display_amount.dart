import 'package:kung_food/kitchen/display_form.dart';
import 'package:kung_food/kitchen/display_term.dart';

/// A rounded amount: at most two terms, largest first, none for a pinch.
class DisplayAmount {
  DisplayAmount(this.form, List<DisplayTerm> terms, {required this.isExact})
    : terms = List.unmodifiable(terms);

  /// Too little to measure.
  DisplayAmount.pinch() : this(DisplayForm.pinch, const [], isExact: false);

  final DisplayForm form;
  final List<DisplayTerm> terms;

  /// Whether the terms add up to the amount with no rounding.
  final bool isExact;
}
