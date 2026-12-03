import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/utils/money.dart';
import '../../../l10n/app_localizations.dart';
import '../../households/domain/entities/household.dart';
import '../domain/entities/finance.dart';

IconData categoryIcon(FinanceCategory? c) => switch (c?.systemKey) {
  'groceries' => LucideIcons.shoppingCart,
  'home' => LucideIcons.house,
  'utilities' => LucideIcons.lightbulb,
  'transport' => LucideIcons.car,
  'health' => LucideIcons.heartPulse,
  'education' => LucideIcons.graduationCap,
  'restaurants' => LucideIcons.utensils,
  'leisure' => LucideIcons.popcorn,
  'shopping' => LucideIcons.shoppingBag,
  'subscriptions' => LucideIcons.repeat,
  'salary' => LucideIcons.briefcase,
  'other_income' => LucideIcons.piggyBank,
  _ => LucideIcons.tag,
};

IconData accountIcon(String kind) => switch (kind) {
  'cash' => LucideIcons.banknote,
  'card' => LucideIcons.creditCard,
  'savings' => LucideIcons.piggyBank,
  'bank' => LucideIcons.landmark,
  _ => LucideIcons.wallet,
};

extension FinanceMessages on AppLocalizations {
  String categoryName(FinanceCategory? c) {
    if (c == null) return noCategory;
    if (c.name != null) return c.name!;
    return switch (c.systemKey) {
      'groceries' => catGroceries,
      'home' => catHome,
      'utilities' => catUtilities,
      'transport' => catTransport,
      'health' => catHealth,
      'education' => catEducation,
      'restaurants' => catRestaurants,
      'leisure' => catLeisure,
      'shopping' => catShopping,
      'subscriptions' => catSubscriptions,
      'salary' => catSalary,
      'other_income' => catOtherIncome,
      _ => catOtherExpense,
    };
  }

  String accountKind(String kind) => switch (kind) {
    'cash' => accountKindCash,
    'card' => accountKindCard,
    'savings' => accountKindSavings,
    'bank' => accountKindBank,
    _ => accountKindOther,
  };

  String recurringFrequency(RecurringFrequency f) => switch (f) {
    RecurringFrequency.weekly => freqWeekly,
    RecurringFrequency.monthly => freqMonthly,
    RecurringFrequency.yearly => freqYearly,
  };

  String monthTitle(DateTime month) {
    final s = DateFormat.yMMMM(localeName).format(month);
    return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  }

  String day(DateTime d) => DateFormat.MMMd(localeName).format(d);

  String money(int cents, String currency) =>
      Money(cents, currency).format(localeName);

  String member(
    String? userId,
    List<HouseholdMember> members, {
    required String? myId,
    required String? myName,
  }) {
    if (userId == null) return memberNoName;
    if (userId == myId) return myName ?? memberYou;
    return members.where((m) => m.userId == userId).firstOrNull?.displayName ??
        memberNoName;
  }
}
