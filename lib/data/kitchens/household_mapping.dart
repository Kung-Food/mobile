import 'package:kung_food/data/api/generated/households/models/household_detail.dart';
import 'package:kung_food/domain/household.dart';

/// Makes the households of the domain of what a server answered.
List<Household> mapHouseholds(List<HouseholdDetail> details) => [
  for (final detail in details)
    Household(id: detail.id, name: detail.name, isSuspended: detail.suspended),
];
