import 'package:intl/intl.dart';

import '../../../l10n/app_localizations.dart';
import '../domain/entities/household.dart';
import '../domain/household_validators.dart';
import '../domain/repositories/household_repository.dart';

extension HouseholdMessages on AppLocalizations {
  String householdFailure(HouseholdFailure failure) => switch (failure) {
    HouseholdFailure.network => householdErrorNetwork,
    HouseholdFailure.forbidden => householdErrorForbidden,
    HouseholdFailure.notFound => householdErrorForbidden,
    HouseholdFailure.lastOwner => householdErrorLastOwner,
    HouseholdFailure.invalidCode => householdErrorInvalidCode,
    HouseholdFailure.expiredCode => householdErrorExpiredCode,
    HouseholdFailure.alreadyMember => householdErrorAlreadyMember,
    HouseholdFailure.limitReached => householdErrorLimit,
    HouseholdFailure.invalidInput => householdErrorInvalidInput,
    HouseholdFailure.unexpected => householdErrorUnexpected,
  };

  String roleLabel(HouseholdRole role) => switch (role) {
    HouseholdRole.owner => roleOwner,
    HouseholdRole.admin => roleAdmin,
    HouseholdRole.member => roleMember,
  };

  String? householdNameError(HouseholdNameError? error) => switch (error) {
    null => null,
    HouseholdNameError.empty => errorHouseholdNameRequired,
    HouseholdNameError.tooLong => errorHouseholdNameTooLong(
      maxHouseholdNameLength,
    ),
  };

  /// El hogar de demostración se muestra con un nombre traducido.
  String householdName(Household household) =>
      household.isDemo ? demoHouseholdName : household.name;

  String shortDate(DateTime date) =>
      DateFormat.yMMMd(localeName).format(date.toLocal());
}
