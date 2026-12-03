import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/clock.dart';
import '../../../../core/utils/money.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../households/application/household_providers.dart';
import '../../../profile/application/profile_providers.dart';
import '../../application/finance_providers.dart';
import '../../domain/entities/finance.dart';
import '../../domain/finance_rules.dart';
import '../../domain/repositories/finance_repository.dart';
import '../finance_messages.dart';
import '../widgets/finance_widgets.dart';

/// Esqueleto común: carga de datos financieros con estados.
class _FinancePage extends ConsumerWidget {
  const _FinancePage({required this.title, required this.builder, this.fab});

  final String title;
  final Widget Function(BuildContext, WidgetRef, FinanceData) builder;
  final Widget? Function(BuildContext, WidgetRef, FinanceData)? fab;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(financeDataProvider);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      floatingActionButton: switch (data) {
        AsyncData(value: final FinanceData d) => fab?.call(context, ref, d),
        _ => null,
      },
      body: SafeArea(
        child: switch (data) {
          AsyncData(value: final FinanceData d) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: VivSize.maxContentWidth,
              ),
              child: builder(context, ref, d),
            ),
          ),
          AsyncData() || AsyncError() => VivErrorState(
            title: l10n.errorGenericTitle,
            message: l10n.errorGenericMessage,
            retryLabel: l10n.retry,
            onRetry: () => ref.invalidate(financeDataProvider),
          ),
          _ => VivLoadingState(label: l10n.loading),
        },
      ),
    );
  }
}

const _listPadding = EdgeInsets.fromLTRB(
  VivSpacing.screenGutter,
  0,
  VivSpacing.screenGutter,
  96,
);

String _currency(WidgetRef ref) =>
    ref.watch(activeHouseholdProvider)?.currencyCode ?? 'USD';

/// Todos los movimientos del mes seleccionado.
class TransactionsScreen extends StatelessWidget {
  const TransactionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _FinancePage(
      title: l10n.transactionsTitle,
      fab: (context, ref, d) => d.accounts.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => showTransactionForm(context, ref, d),
              icon: const Icon(LucideIcons.plus),
              label: Text(l10n.addTransaction),
            ),
      builder: (context, ref, d) {
        final month = ref.watch(selectedMonthProvider);
        final currency = _currency(ref);
        final txs = d.transactions
            .where((t) => inMonth(t.occurredOn, month))
            .toList();
        return ListView(
          padding: _listPadding,
          children: [
            const MonthSwitcher(),
            if (txs.isEmpty)
              VivNotice(message: l10n.noTransactions)
            else
              VivCard(
                padding: const EdgeInsets.symmetric(vertical: VivSpacing.xs),
                child: Column(
                  children: [
                    for (final t in txs)
                      TransactionTile(
                        tx: t,
                        data: d,
                        currency: currency,
                        onTap: () async {
                          final ok = await showVivConfirmDialog(
                            context,
                            title: l10n.deleteTransaction,
                            message:
                                '${l10n.money(t.cents, currency)} · ${l10n.day(t.occurredOn)}',
                            confirmLabel: l10n.delete,
                            cancelLabel: l10n.cancel,
                            destructive: true,
                          );
                          if (!ok) return;
                          try {
                            await ref
                                .read(financeActionsProvider)
                                .deleteTransaction(t.id);
                          } on FinanceFailure {
                            if (context.mounted) showFinanceError(context);
                          }
                        },
                      ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Cuentas compartidas y personales con su saldo.
class AccountsScreen extends StatelessWidget {
  const AccountsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _FinancePage(
      title: l10n.accountsTitle,
      fab: (context, ref, d) => FloatingActionButton.extended(
        onPressed: () => showAccountForm(context, ref),
        icon: const Icon(LucideIcons.plus),
        label: Text(l10n.addAccount),
      ),
      builder: (context, ref, d) {
        final currency = _currency(ref);
        final text = Theme.of(context).textTheme;
        if (d.accounts.isEmpty) {
          return VivEmptyState(
            icon: LucideIcons.wallet,
            title: l10n.financeNoAccountTitle,
            message: l10n.financeNoAccountMessage,
          );
        }
        return ListView(
          padding: _listPadding,
          children: [
            for (final a in d.accounts)
              Padding(
                padding: const EdgeInsets.only(bottom: VivSpacing.md),
                child: VivCard(
                  child: Row(
                    children: [
                      Icon(
                        accountIcon(a.kind),
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: VivSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: VivSpacing.xs,
                          children: [
                            Text(a.name, style: text.titleMedium),
                            Text(
                              l10n.money(
                                accountBalanceCents(a, d.transactions),
                                currency,
                              ),
                              style: text.headlineSmall,
                            ),
                            Wrap(
                              spacing: VivSpacing.sm,
                              runSpacing: VivSpacing.xs,
                              children: [
                                VivBadge(label: l10n.accountKind(a.kind)),
                                VivBadge(
                                  label: a.isPersonal
                                      ? l10n.accountPersonal
                                      : l10n.accountShared,
                                  tone: a.isPersonal
                                      ? VivBadgeTone.info
                                      : VivBadgeTone.success,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.deleteAccount,
                        icon: const Icon(LucideIcons.trash2),
                        onPressed: () async {
                          final ok = await showVivConfirmDialog(
                            context,
                            title: l10n.deleteAccountConfirmTitle(a.name),
                            message: l10n.deleteAccountConfirmMessage,
                            confirmLabel: l10n.delete,
                            cancelLabel: l10n.cancel,
                            destructive: true,
                          );
                          if (!ok) return;
                          try {
                            await ref
                                .read(financeActionsProvider)
                                .deleteAccount(a.id);
                          } on FinanceFailure {
                            if (context.mounted) showFinanceError(context);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Presupuesto mensual por categoría de gasto.
class BudgetsScreen extends StatelessWidget {
  const BudgetsScreen({super.key});

  Future<void> _edit(
    BuildContext context,
    WidgetRef ref,
    FinanceCategory c,
    Budget? current,
  ) {
    final l10n = AppLocalizations.of(context);
    final currency = _currency(ref);
    final formKey = GlobalKey<FormState>();
    final amount = TextEditingController(
      text: current == null
          ? ''
          : Money(current.cents, currency).toDecimalString(),
    );
    return showVivBottomSheet<void>(
      context,
      title: l10n.setBudget(l10n.categoryName(c)),
      builder: (sheet) => SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: VivSpacing.lg,
            children: [
              AmountField(
                controller: amount,
                label: l10n.budgetAmountLabel(currency),
              ),
              VivButton(
                label: l10n.save,
                expand: true,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  Navigator.of(sheet).pop();
                  try {
                    await ref
                        .read(financeActionsProvider)
                        .setBudget(c.id, Money.parseCents(amount.text)!);
                  } on FinanceFailure {
                    if (context.mounted) showFinanceError(context);
                  }
                },
              ),
              if (current != null)
                VivButton(
                  label: l10n.removeBudget,
                  variant: VivButtonVariant.secondary,
                  expand: true,
                  onPressed: () async {
                    Navigator.of(sheet).pop();
                    try {
                      await ref
                          .read(financeActionsProvider)
                          .deleteBudget(current.id);
                    } on FinanceFailure {
                      if (context.mounted) showFinanceError(context);
                    }
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _FinancePage(
      title: l10n.budgetsTitle,
      builder: (context, ref, d) {
        final currency = _currency(ref);
        final month = ref.watch(selectedMonthProvider);
        final budgets =
            ref.watch(monthBudgetsProvider).value ?? const <Budget>[];
        final spent = spentByCategory(d.transactions, month);
        final expenseCategories = d.categories.where(
          (c) => c.kind == CategoryKind.expense,
        );
        return ListView(
          padding: _listPadding,
          children: [
            const MonthSwitcher(),
            VivCard(
              padding: const EdgeInsets.symmetric(vertical: VivSpacing.xs),
              child: Column(
                children: [
                  for (final c in expenseCategories)
                    Builder(
                      builder: (context) {
                        final b = budgets
                            .where((b) => b.categoryId == c.id)
                            .firstOrNull;
                        final used = spent[c.id] ?? 0;
                        return VivListTile(
                          icon: categoryIcon(c),
                          title: l10n.categoryName(c),
                          subtitle: b == null
                              ? l10n.noBudget
                              : l10n.budgetUsage(
                                  l10n.money(used, currency),
                                  l10n.money(b.cents, currency),
                                ),
                          showChevron: true,
                          onTap: () => _edit(context, ref, c, b),
                        );
                      },
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Facturas y suscripciones con su próximo pago.
class RecurringScreen extends StatelessWidget {
  const RecurringScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref, FinanceData d) {
    final l10n = AppLocalizations.of(context);
    final currency = _currency(ref);
    final formKey = GlobalKey<FormState>();
    final name = TextEditingController();
    final amount = TextEditingController();
    var frequency = RecurringFrequency.monthly;
    var accountId = d.accounts.first.id;
    var subscription = false;
    var due = ref.read(clockProvider)();
    final categories = d.categories
        .where((c) => c.kind == CategoryKind.expense)
        .toList();
    String? categoryId;
    return showVivBottomSheet<void>(
      context,
      title: l10n.addRecurring,
      builder: (sheet) => StatefulBuilder(
        builder: (context, setState) => SingleChildScrollView(
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VivTextField(
                  label: l10n.recurringNameLabel,
                  controller: name,
                  prefixIcon: LucideIcons.receipt,
                  validator: (v) =>
                      (v ?? '').trim().isEmpty ? l10n.errorNameRequired2 : null,
                ),
                const SizedBox(height: VivSpacing.lg),
                AmountField(
                  controller: amount,
                  label: l10n.amountLabel(currency),
                ),
                const SizedBox(height: VivSpacing.lg),
                VivSectionHeader(title: l10n.frequencyLabel),
                const SizedBox(height: VivSpacing.sm),
                VivChoiceChips<RecurringFrequency>(
                  selected: frequency,
                  onSelected: (v) => setState(() => frequency = v),
                  options: [
                    for (final f in RecurringFrequency.values)
                      VivOption(value: f, label: l10n.recurringFrequency(f)),
                  ],
                ),
                const SizedBox(height: VivSpacing.lg),
                VivSectionHeader(title: l10n.accountLabel),
                const SizedBox(height: VivSpacing.sm),
                VivChoiceChips<String>(
                  selected: accountId,
                  onSelected: (v) => setState(() => accountId = v),
                  options: [
                    for (final a in d.accounts)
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
                  title: l10n.nextDueLabel,
                  subtitle: l10n.day(due),
                  showChevron: true,
                  onTap: () async {
                    final picked = await showDatePicker(
                      context: context,
                      initialDate: due,
                      firstDate: DateTime(2000),
                      lastDate: DateTime(2100),
                    );
                    if (picked != null) setState(() => due = picked);
                  },
                ),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  value: subscription,
                  onChanged: (v) => setState(() => subscription = v),
                  title: Text(l10n.subscriptionLabel),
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
                          .addRecurring(
                            RecurringExpense(
                              id: '',
                              accountId: accountId,
                              categoryId: categoryId,
                              name: name.text.trim(),
                              cents: Money.parseCents(amount.text)!,
                              frequency: frequency,
                              nextDueOn: DateTime(due.year, due.month, due.day),
                              isSubscription: subscription,
                            ),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _FinancePage(
      title: l10n.recurringTitle,
      fab: (context, ref, d) => d.accounts.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _add(context, ref, d),
              icon: const Icon(LucideIcons.plus),
              label: Text(l10n.addRecurring),
            ),
      builder: (context, ref, d) {
        final currency = _currency(ref);
        final text = Theme.of(context).textTheme;
        final active = d.recurring.where((r) => r.active).toList()
          ..sort((a, b) => a.nextDueOn.compareTo(b.nextDueOn));
        if (active.isEmpty) {
          return VivEmptyState(
            icon: LucideIcons.repeat,
            title: l10n.recurringTitle,
            message: l10n.recurringEmpty,
          );
        }
        final monthly = active.fold(0, (s, r) => s + monthlyEquivalentCents(r));
        return ListView(
          padding: _listPadding,
          children: [
            VivCard(
              tone: VivCardTone.tonal,
              child: Text(
                l10n.recurringMonthly(l10n.money(monthly, currency)),
                style: text.titleMedium,
              ),
            ),
            const SizedBox(height: VivSpacing.lg),
            for (final r in active)
              Padding(
                padding: const EdgeInsets.only(bottom: VivSpacing.md),
                child: VivCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: VivSpacing.sm,
                    children: [
                      Row(
                        children: [
                          Icon(
                            categoryIcon(d.category(r.categoryId)),
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          const SizedBox(width: VivSpacing.md),
                          Expanded(
                            child: Text(r.name, style: text.titleMedium),
                          ),
                          IconButton(
                            tooltip: l10n.delete,
                            icon: const Icon(LucideIcons.trash2),
                            onPressed: () async {
                              try {
                                await ref
                                    .read(financeActionsProvider)
                                    .deleteRecurring(r.id);
                              } on FinanceFailure {
                                if (context.mounted) showFinanceError(context);
                              }
                            },
                          ),
                        ],
                      ),
                      Text(
                        '${l10n.money(r.cents, currency)} · ${l10n.recurringFrequency(r.frequency)}',
                        style: text.bodyLarge,
                      ),
                      Text(
                        l10n.nextDue(l10n.day(r.nextDueOn)),
                        style: text.bodySmall?.copyWith(
                          color: context.vivColors.textSecondary,
                        ),
                      ),
                      if (r.isSubscription)
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: VivBadge(label: l10n.subscriptionBadge),
                        ),
                      VivButton(
                        label: l10n.payNow,
                        icon: LucideIcons.check,
                        variant: VivButtonVariant.secondary,
                        onPressed: () async {
                          try {
                            await ref
                                .read(financeActionsProvider)
                                .payRecurring(r);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(l10n.paymentRecorded)),
                              );
                            }
                          } on FinanceFailure {
                            if (context.mounted) showFinanceError(context);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// Quién debe a quién por gastos compartidos y pagos sugeridos.
class BalancesScreen extends StatelessWidget {
  const BalancesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _FinancePage(
      title: l10n.balancesTitle,
      builder: (context, ref, d) {
        final currency = _currency(ref);
        final members = ref.watch(activeMembersProvider);
        final myId = ref.watch(financeRepositoryProvider).currentUserId;
        final myName = ref.watch(myProfileProvider).value?.displayName;
        final balances = memberBalances(d.transactions);
        final suggestions = suggestSettlements(balances);
        final shared = d.accounts.where((a) => !a.isPersonal).toList();
        String name(String id) =>
            l10n.member(id, members, myId: myId, myName: myName);
        String m(int c) => l10n.money(c, currency);
        if (balances.isEmpty) {
          return VivEmptyState(
            icon: LucideIcons.scale,
            title: l10n.balancesTitle,
            message: l10n.balancesEmpty,
          );
        }
        return ListView(
          padding: _listPadding,
          children: [
            VivCard(
              padding: const EdgeInsets.symmetric(vertical: VivSpacing.xs),
              child: Column(
                children: [
                  for (final e in balances.entries)
                    VivListTile(
                      icon: e.value > 0
                          ? LucideIcons.trendingUp
                          : LucideIcons.trendingDown,
                      title: name(e.key),
                      subtitle: switch ((e.key == myId, e.value > 0)) {
                        (true, true) => l10n.youAreOwed(m(e.value)),
                        (true, false) => l10n.youOweTotal(m(-e.value)),
                        (false, true) => l10n.isOwed(m(e.value)),
                        (false, false) => l10n.owes(m(-e.value)),
                      },
                    ),
                ],
              ),
            ),
            const SizedBox(height: VivSpacing.xl),
            VivSectionHeader(title: l10n.suggestedPayments),
            const SizedBox(height: VivSpacing.sm),
            for (final s in suggestions)
              Padding(
                padding: const EdgeInsets.only(bottom: VivSpacing.md),
                child: VivCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: VivSpacing.sm,
                    children: [
                      Text(
                        s.toUserId == myId
                            ? '${name(s.fromUserId)} · ${l10n.owesYou(m(s.cents))}'
                            : s.fromUserId == myId
                            ? '${name(s.toUserId)} · ${l10n.youOwe(m(s.cents))}'
                            : l10n.settleSuggestion(
                                name(s.fromUserId),
                                name(s.toUserId),
                                m(s.cents),
                              ),
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      if (shared.isNotEmpty)
                        VivButton(
                          label: l10n.settleUp,
                          icon: LucideIcons.handCoins,
                          variant: VivButtonVariant.secondary,
                          onPressed: () async {
                            try {
                              await ref
                                  .read(financeActionsProvider)
                                  .settle(s, shared.first.id);
                            } on FinanceFailure {
                              if (context.mounted) showFinanceError(context);
                            }
                          },
                        ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
