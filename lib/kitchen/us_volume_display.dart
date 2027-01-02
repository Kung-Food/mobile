import 'package:kung_food/kitchen/dimension.dart';
import 'package:kung_food/kitchen/display_amount.dart';
import 'package:kung_food/kitchen/display_form.dart';
import 'package:kung_food/kitchen/display_term.dart';
import 'package:kung_food/kitchen/display_tolerance.dart';
import 'package:kung_food/kitchen/displayed_quantity.dart';
import 'package:kung_food/kitchen/quantity.dart';
import 'package:kung_food/kitchen/quantity_kind.dart';
import 'package:kung_food/kitchen/rational.dart';
import 'package:kung_food/kitchen/rational_rounding.dart';
import 'package:kung_food/kitchen/unit.dart';
import 'package:kung_food/kitchen/unit_system.dart';

/// Rounding of US volumes to kitchen measures. All arithmetic is exact, in
/// teaspoons.
abstract final class UsVolumeDisplay {
  static final _eighth = Rational.fromInts(1, 8);
  static final _tablespoon = Rational.fromInts(3);
  static final _cup = Rational.fromInts(48);

  static final _teaspoonMeasures = [
    Rational.fromInts(1, 8),
    Rational.fromInts(1, 4),
    Rational.fromInts(1, 2),
    Rational.fromInts(3, 4),
    Rational.one,
    Rational.fromInts(3, 2),
    Rational.fromInts(2),
    Rational.fromInts(5, 2),
  ];

  static final _tablespoonMeasures = [
    Rational.one,
    Rational.fromInts(3, 2),
    Rational.fromInts(2),
    Rational.fromInts(3),
  ];

  static final _compoundTablespoons = [
    Rational.fromInts(1, 2),
    Rational.one,
    Rational.fromInts(3, 2),
    Rational.fromInts(2),
    Rational.fromInts(3),
  ];

  static final _compoundLeadTablespoons = [
    Rational.one,
    Rational.fromInts(2),
    Rational.fromInts(3),
  ];

  static final _compoundTeaspoons = [
    Rational.fromInts(1, 8),
    Rational.fromInts(1, 4),
    Rational.fromInts(1, 2),
    Rational.fromInts(3, 4),
    Rational.one,
    Rational.fromInts(3, 2),
    Rational.fromInts(2),
  ];

  static const _cupDenominators = [3, 4];

  /// Refuses what is no US volume.
  static DisplayedQuantity display(Quantity quantity, [Rational? tolerance]) {
    final allowed = tolerance ?? DisplayTolerance.standard;
    if (allowed.sign < 0) {
      throw ArgumentError.value(allowed, 'tolerance', 'is negative');
    }
    if (quantity.kind == QuantityKind.toTaste) {
      return const DisplayedQuantity.toTaste();
    }
    final unit = quantity.unit;
    if (unit == null ||
        unit.dimension != Dimension.volume ||
        unit.system != UnitSystem.us) {
      throw ArgumentError.value(unit?.code, 'quantity', 'is no US volume');
    }
    final perUnit = unit.toBase.divideBy(Unit.teaspoon.toBase);
    final high = quantity.hi;
    return DisplayedQuantity(
      quantity.kind,
      _roundToAmount(quantity.lo * perUnit, allowed),
      high == null ? null : _roundToAmount(high * perUnit, allowed),
    );
  }

  /// The amount in teaspoons only, for a small metric volume.
  static DisplayAmount roundTeaspoons(Rational teaspoons, Rational tolerance) =>
      _roundToAmount(teaspoons, tolerance, teaspoonsOnly: true);

  static DisplayAmount _roundToAmount(
    Rational teaspoons,
    Rational tolerance, {
    bool teaspoonsOnly = false,
  }) {
    if (teaspoons.sign == 0) {
      return DisplayAmount(DisplayForm.measure, [
        DisplayTerm(Rational.zero, Unit.teaspoon),
      ], isExact: true);
    }
    final singles = _listSingleTerms(teaspoons);
    if (teaspoonsOnly) {
      singles.removeWhere((terms) => terms.first.unit != Unit.teaspoon);
    }
    final single = _findNearest(singles, teaspoons, tolerance);
    if (single != null) return _buildAmount(single, teaspoons);
    if (teaspoons < _eighth) return DisplayAmount.pinch();
    if (!teaspoonsOnly) {
      final compound = _findNearest(
        _listCompoundTerms(teaspoons),
        teaspoons,
        tolerance,
      );
      if (compound != null) return _buildAmount(compound, teaspoons);
    }
    if (teaspoons < _tablespoon) {
      final eighths = RationalRounding.floor(
        teaspoons * Rational.fromInts(8) + Rational.fromInts(1, 2),
      );
      return _buildAmount([
        DisplayTerm(Rational(eighths, BigInt.from(8)), Unit.teaspoon),
      ], teaspoons);
    }
    return _buildAmount(
      _findNearest(
        [..._listSingleTerms(teaspoons), ..._listCompoundTerms(teaspoons)],
        teaspoons,
        null,
      )!,
      teaspoons,
    );
  }

  static DisplayAmount _buildAmount(
    List<DisplayTerm> terms,
    Rational teaspoons,
  ) => DisplayAmount(
    DisplayForm.measure,
    terms,
    isExact: _sumTeaspoons(terms) == teaspoons,
  );

  static List<List<DisplayTerm>> _listSingleTerms(Rational teaspoons) => [
    for (final amount in _teaspoonMeasures)
      [DisplayTerm(amount, Unit.teaspoon)],
    for (final amount in _tablespoonMeasures)
      [DisplayTerm(amount, Unit.tablespoon)],
    for (final amount in _listCupsNear(teaspoons))
      [DisplayTerm(amount, Unit.cup)],
  ];

  static List<List<DisplayTerm>> _listCompoundTerms(Rational teaspoons) => [
    for (final second in _compoundTablespoons)
      for (final lead in _listCupsNear(teaspoons - second * _tablespoon))
        [DisplayTerm(lead, Unit.cup), DisplayTerm(second, Unit.tablespoon)],
    for (final lead in _compoundLeadTablespoons)
      for (final second in _compoundTeaspoons)
        [
          DisplayTerm(lead, Unit.tablespoon),
          DisplayTerm(second, Unit.teaspoon),
        ],
  ];

  /// Lists the quarter and third cups, from a quarter cup up, on either side of
  /// the teaspoons.
  static Iterable<Rational> _listCupsNear(Rational teaspoons) {
    final cups = <Rational>{};
    for (final denominator in _cupDenominators) {
      final steps = teaspoons.divideBy(_cup) * Rational.fromInts(denominator);
      final floor = RationalRounding.floor(steps);
      for (final step in [floor, floor + BigInt.one]) {
        if (step >= BigInt.one) {
          cups.add(Rational(step, BigInt.from(denominator)));
        }
      }
    }
    return cups;
  }

  /// The best of the candidates within the tolerance, or of all of them without
  /// one. The first of equals wins.
  static List<DisplayTerm>? _findNearest(
    List<List<DisplayTerm>> candidates,
    Rational teaspoons,
    Rational? tolerance,
  ) {
    List<DisplayTerm>? best;
    for (final candidate in candidates) {
      if (tolerance != null &&
          _measureDistance(candidate, teaspoons) > tolerance * teaspoons) {
        continue;
      }
      if (best == null || _compareCandidates(candidate, best, teaspoons) < 0) {
        best = candidate;
      }
    }
    return best;
  }

  /// Orders by distance, then fewer terms, then simpler fractions, then the
  /// larger first measure.
  static int _compareCandidates(
    List<DisplayTerm> a,
    List<DisplayTerm> b,
    Rational teaspoons,
  ) {
    var order = _measureDistance(
      a,
      teaspoons,
    ).compareTo(_measureDistance(b, teaspoons));
    if (order == 0) order = a.length.compareTo(b.length);
    if (order == 0) order = _calculateCost(a).compareTo(_calculateCost(b));
    if (order == 0) order = _measureLead(b).compareTo(_measureLead(a));
    return order;
  }

  static Rational _measureLead(List<DisplayTerm> terms) =>
      terms.first.amount * terms.first.unit!.toBase;

  static Rational _measureDistance(
    List<DisplayTerm> terms,
    Rational teaspoons,
  ) {
    final difference = _sumTeaspoons(terms) - teaspoons;
    return difference.sign < 0 ? Rational.zero - difference : difference;
  }

  static int _calculateCost(List<DisplayTerm> terms) {
    var cost = 0;
    for (final term in terms) {
      cost += switch (term.amount.denominator.toInt()) {
        1 => 0,
        2 => 1,
        4 => 2,
        3 => 3,
        8 => 4,
        _ => 5,
      };
    }
    return cost;
  }

  static Rational _sumTeaspoons(List<DisplayTerm> terms) {
    var total = Rational.zero;
    for (final term in terms) {
      total += term.amount * term.unit!.toBase.divideBy(Unit.teaspoon.toBase);
    }
    return total;
  }
}
