import 'package:kung_food/domain/time_kind.dart';

/// One of a recipe's times.
class TimeFact {
  const TimeFact(this.kind, this.minutes);

  final TimeKind kind;
  final int minutes;

  @override
  bool operator ==(Object other) =>
      other is TimeFact && other.kind == kind && other.minutes == minutes;

  @override
  int get hashCode => Object.hash(kind, minutes);

  @override
  String toString() => '${kind.name} $minutes';
}

/// Gives the times to say: the total only when it is not prep plus cook.
List<TimeFact> listTimeFacts({int? prep, int? cook, int? total}) {
  final sum = prep == null || cook == null ? null : prep + cook;
  return [
    if (prep != null) TimeFact(TimeKind.prep, prep),
    if (cook != null) TimeFact(TimeKind.cook, cook),
    if (total != null && total != sum) TimeFact(TimeKind.total, total),
  ];
}
