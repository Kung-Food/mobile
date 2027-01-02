import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/time_fact.dart';
import 'package:kung_food/domain/time_kind.dart';

void main() {
  const prep = TimeFact(TimeKind.prep, 15);
  const cook = TimeFact(TimeKind.cook, 30);

  test('the total is said only when it is not prep plus cook', () {
    expect(listTimeFacts(prep: 15, cook: 30, total: 45), [prep, cook]);
    expect(listTimeFacts(prep: 15, cook: 30, total: 60), [
      prep,
      cook,
      const TimeFact(TimeKind.total, 60),
    ]);
    expect(listTimeFacts(prep: 15, cook: 30), [prep, cook]);
    expect(listTimeFacts(prep: 15, total: 15), [
      prep,
      const TimeFact(TimeKind.total, 15),
    ]);
    expect(listTimeFacts(), isEmpty);
  });
}
