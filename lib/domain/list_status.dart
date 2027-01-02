/// What the list says it is showing.
sealed class ListStatus {
  const ListStatus();
}

final class SearchStatus extends ListStatus {
  const SearchStatus({
    required this.term,
    required this.shown,
    required this.isFiltered,
  });

  final String term;
  final int shown;
  final bool isFiltered;
}

final class FilteredStatus extends ListStatus {
  const FilteredStatus({required this.shown, required this.total});

  final int shown;

  /// How many recipes the household has.
  final int total;
}

/// Judges what to say of the list, which is nothing with no search and no
/// filter.
ListStatus? judgeListStatus({
  required String term,
  required int shown,
  required int total,
  required bool isFiltered,
}) {
  final typed = term.trim();
  if (typed.isNotEmpty) {
    return SearchStatus(term: typed, shown: shown, isFiltered: isFiltered);
  }
  return isFiltered ? FilteredStatus(shown: shown, total: total) : null;
}
