import 'package:kung_food/kitchen/display_amount.dart';
import 'package:kung_food/kitchen/displayed_quantity.dart';
import 'package:kung_food/kitchen/rational.dart';

import 'kitchen_tables.dart';

/// Writes the kind, form, terms and exactness of a shown quantity as one line.
String describeDisplay(DisplayedQuantity shown) => _joinEnds(
  shown.kind.name,
  _describeAmount(shown.low),
  _describeAmount(shown.high),
);

/// Writes what a row expects as [describeDisplay] writes what is shown.
String describeExpectedDisplay(Map<String, Object?> expected) => _joinEnds(
  expected['kind']! as String,
  _describeExpectedAmount(expected['low']),
  _describeExpectedAmount(expected['high']),
);

String _joinEnds(String kind, String low, String high) =>
    '$kind low=[$low] high=[$high]';

String _describeAmount(DisplayAmount? amount) {
  if (amount == null) return '';
  return _joinAmount(amount.form.name, amount.isExact, [
    for (final term in amount.terms)
      _describeTerm(term.amount, term.unit?.code),
  ]);
}

String _describeExpectedAmount(Object? amount) {
  if (amount == null) return '';
  final row = amount as Map<String, Object?>;
  return _joinAmount(row['form']! as String, row['exact']! as bool, [
    for (final term
        in (row['terms']! as List<Object?>).cast<Map<String, Object?>>())
      _describeTerm(parseFraction(term['amount']), term['unit'] as String?),
  ]);
}

String _joinAmount(String form, bool isExact, List<String> terms) =>
    '$form/${isExact ? 'exact' : 'rounded'}/${terms.join(' + ')}';

String _describeTerm(Rational amount, String? unit) =>
    unit == null ? '$amount' : '$amount $unit';
