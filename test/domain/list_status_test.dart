import 'package:flutter_test/flutter_test.dart';
import 'package:kung_food/domain/list_status.dart';

void main() {
  ListStatus? judge({String term = '', int shown = 2, bool filtered = false}) =>
      judgeListStatus(term: term, shown: shown, total: 5, isFiltered: filtered);

  test('a plain list says nothing', () {
    expect(judge(), isNull);
  });

  test('a filtered list says how many of all it shows', () {
    final status = judge(filtered: true) as FilteredStatus;
    expect((status.shown, status.total), (2, 5));
  });

  test('a search says how many match it, and whether filters narrow it', () {
    final status = judge(term: ' soup ', filtered: true) as SearchStatus;
    expect((status.term, status.shown, status.isFiltered), ('soup', 2, true));
  });
}
