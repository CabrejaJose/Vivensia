import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/clock.dart';
import '../../../../core/utils/money.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../households/application/household_providers.dart';
import '../../application/finance_providers.dart';
import '../../domain/entities/finance.dart';
import '../../domain/repositories/finance_repository.dart';
import '../finance_messages.dart';

void showFinanceError(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(l10n.financeError)));
}

/// Campo de importe con validación (céntimos exactos).
class AmountField extends StatelessWidget {
  const AmountField({
    required this.controller,
    required this.label,
    super.key,
    this.allowZero = false,
  });

  final TextEditingController controller;
  final String label;
  final bool allowZero;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return VivTextField(
      label: label,
      controller: controller,
      prefixIcon: LucideIcons.coins,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))],
      validator: (v) {
        final cents = Money.parseCents(v ?? '');
        if (allowZero && (v ?? '').trim().isEmpty) return null;
        return cents == null || (!allowZero && cents <= 0)
            ? l10n.errorAmountInvalid
            : null;
      },
    );
  }
}

/// Selector de mes (‹ diciembre de 2026 ›).
class MonthSwitcher extends ConsumerWidget {
  const MonthSwitcher({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final month = ref.watch(selectedMonthProvider);
    final controller = ref.read(selectedMonthProvider.notifier);
    return Row(
      children: [
        IconButton(
          tooltip: l10n.previousMonth,
          icon: const Icon(LucideIcons.chevronLeft),
          onPressed: controller.previous,
        ),
        Expanded(
          child: Text(
            l10n.monthTitle(month),
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.titleMedium,
          ),
        ),
        IconButton(
          tooltip: l10n.nextMonth,
          icon: const Icon(LucideIcons.chevronRight),
          onPressed: controller.next,
        ),
      ],
    );
  }
}

/// Fila de movimiento.
class TransactionTile extends StatelessWidget {
  const TransactionTile({
    required this.tx,
    required this.data,
    required this.currency,
    super.key,
    this.onTap,
  });

  final FinanceTransaction tx;
  final FinanceData data;
  final String currency;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final viv = context.vivColors;
    final category = data.category(tx.categoryId);
    final account = data.account(tx.accountId);
    final isIncome = tx.kind == TransactionKind.income;
    final title = tx.kind == TransactionKind.settlement
        ? l10n.transactionKindSettlement
        : (tx.note ?? l10n.categoryName(category));
    final subtitle = [
      l10n.day(tx.occurredOn),
      if (tx.note != null && tx.kind != TransactionKind.settlement)
        l10n.categoryName(category),
      ?account?.name,
    ].join(' · ');
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    // Sin ListTile.trailing: con texto grande el importe pasa a otra línea.
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: VivSpacing.lg,
          vertical: VivSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: scheme.primaryContainer,
              child: Icon(
                tx.kind == TransactionKind.settlement
                    ? LucideIcons.handCoins
                    : categoryIcon(category),
                size: VivSize.iconMd,
                color: scheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(width: VivSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      spacing: VivSpacing.sm,
                      children: [
                        Text(title, style: text.bodyLarge),
                        Text(
                          '${isIncome ? '+' : '−'}${l10n.money(tx.cents, currency)}',
                          style: text.labelLarge?.copyWith(
                            color: isIncome ? viv.success : viv.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    subtitle,
                    style: text.bodySmall?.copyWith(color: viv.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Formulario de nuevo movimiento.
Future<void> showTransactionForm(
  BuildContext context,
  WidgetRef ref,
  FinanceData data,
) {
  final l10n = AppLocalizations.of(context);
  final currency = ref.read(activeHouseholdProvider)?.currencyCode ?? 'USD';
  final formKey = GlobalKey<FormState>();
  final amount = TextEditingController();
  final note = TextEditingController();
  var kind = TransactionKind.expense;
  var accountId = data.accounts.first.id;
  String? categoryId;
  var date = ref.read(clockProvider)();
  var split = false;

  return showVivBottomSheet<void>(
    context,
    title: l10n.addTransaction,
    // Consumer: los integrantes pueden terminar de cargarse con la hoja abierta.
    builder: (sheet) => Consumer(
      builder: (context, sheetRef, _) {
        final members = sheetRef.watch(activeMembersProvider);
        return StatefulBuilder(
          builder: (context, setState) {
            final account = data.account(accountId)!;
            final categories = data.categories
                .where(
                  (c) =>
                      c.kind ==
                      (kind == TransactionKind.income
                          ? CategoryKind.income
                          : CategoryKind.expense),
                )
                .toList();
            final canSplit =
                kind == TransactionKind.expense &&
                !account.isPersonal &&
                members.length > 1;
            return SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    VivSegmentedControl<TransactionKind>(
                      selected: kind,
                      onChanged: (v) => setState(() {
                        kind = v;
                        categoryId = null;
                      }),
                      options: [
                        VivOption(
                          value: TransactionKind.expense,
                          label: l10n.transactionKindExpense,
                        ),
                        VivOption(
                          value: TransactionKind.income,
                          label: l10n.transactionKindIncome,
                        ),
                      ],
                    ),
                    const SizedBox(height: VivSpacing.lg),
                    AmountField(
                      controller: amount,
                      label: l10n.amountLabel(currency),
                    ),
                    const SizedBox(height: VivSpacing.lg),
                    VivSectionHeader(title: l10n.accountLabel),
                    const SizedBox(height: VivSpacing.sm),
                    VivChoiceChips<String>(
                      selected: accountId,
                      onSelected: (v) => setState(() => accountId = v),
                      options: [
                        for (final a in data.accounts)
                          VivOption(
                            value: a.id,
                            label: a.name,
                            icon: accountIcon(a.kind),
                          ),
                      ],
                    ),
                    const SizedBox(height: VivSpacing.lg),
                    VivSectionHeader(title: l10n.categoryLabel),
                    const SizedBox(height: VivSpacing.sm),
                    VivChoiceChips<String>(
                      selected: categoryId,
                      onSelected: (v) => setState(() => categoryId = v),
                      options: [
                        for (final c in categories)
                          VivOption(
                            value: c.id,
                            label: l10n.categoryName(c),
                            icon: categoryIcon(c),
                          ),
                      ],
                    ),
                    const SizedBox(height: VivSpacing.lg),
                    VivListTile(
                      icon: LucideIcons.calendar,
                      title: l10n.dateLabel,
                      subtitle: l10n.day(date),
                      showChevron: true,
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: context,
                          initialDate: date,
                          firstDate: DateTime(2000),
                          lastDate: DateTime(2100),
                        );
                        if (picked != null) setState(() => date = picked);
                      },
                    ),
                    VivTextField(label: l10n.noteLabel, controller: note),
                    if (canSplit)
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        value: split,
                        onChanged: (v) => setState(() => split = v),
                        title: Text(l10n.splitEqually),
                        subtitle: Text(l10n.splitEquallyHint),
                      ),
                    const SizedBox(height: VivSpacing.xl),
                    VivButton(
                      label: l10n.save,
                      expand: true,
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        Navigator.of(sheet).pop();
                        try {
                          await ref
                              .read(financeActionsProvider)
                              .addTransaction(
                                accountId: accountId,
                                kind: kind,
                                cents: Money.parseCents(amount.text)!,
                                date: date,
                                categoryId: categoryId,
                                note: note.text,
                                splitAmong: canSplit && split
                                    ? members.map((m) => m.userId).toList()
                                    : const [],
                              );
                        } on FinanceFailure {
                          if (context.mounted) showFinanceError(context);
                        }
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    ),
  );
}

/// Formulario de nueva cuenta.
Future<void> showAccountForm(BuildContext context, WidgetRef ref) {
  final l10n = AppLocalizations.of(context);
  final currency = ref.read(activeHouseholdProvider)?.currencyCode ?? 'USD';
  final formKey = GlobalKey<FormState>();
  final name = TextEditingController();
  final opening = TextEditingController();
  var kind = 'bank';
  var personal = false;
  return showVivBottomSheet<void>(
    context,
    title: l10n.addAccount,
    builder: (sheet) => StatefulBuilder(
      builder: (context, setState) => SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VivTextField(
                label: l10n.accountNameLabel,
                controller: name,
                prefixIcon: accountIcon(kind),
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? l10n.errorNameRequired2 : null,
              ),
              const SizedBox(height: VivSpacing.lg),
              VivSectionHeader(title: l10n.accountKindLabel),
              const SizedBox(height: VivSpacing.sm),
              VivChoiceChips<String>(
                selected: kind,
                onSelected: (v) => setState(() => kind = v),
                options: [
                  for (final k in accountKinds)
                    VivOption(
                      value: k,
                      label: l10n.accountKind(k),
                      icon: accountIcon(k),
                    ),
                ],
              ),
              const SizedBox(height: VivSpacing.lg),
              VivSectionHeader(title: l10n.accountVisibilityLabel),
              const SizedBox(height: VivSpacing.sm),
              VivSegmentedControl<bool>(
                selected: personal,
                onChanged: (v) => setState(() => personal = v),
                options: [
                  VivOption(
                    value: false,
                    label: l10n.accountShared,
                    icon: LucideIcons.users,
                  ),
                  VivOption(
                    value: true,
                    label: l10n.accountPersonal,
                    icon: LucideIcons.lock,
                  ),
                ],
              ),
              const SizedBox(height: VivSpacing.sm),
              VivNotice(
                message: personal
                    ? l10n.accountPersonalHint
                    : l10n.accountSharedHint,
              ),
              const SizedBox(height: VivSpacing.lg),
              AmountField(
                controller: opening,
                label: l10n.openingBalanceLabel(currency),
                allowZero: true,
              ),
              const SizedBox(height: VivSpacing.xl),
              VivButton(
                label: l10n.save,
                expand: true,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  Navigator.of(sheet).pop();
                  try {
                    await ref
                        .read(financeActionsProvider)
                        .createAccount(
                          name: name.text,
                          kind: kind,
                          personal: personal,
                          openingCents: Money.parseCents(opening.text) ?? 0,
                        );
                  } on FinanceFailure {
                    if (context.mounted) showFinanceError(context);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
