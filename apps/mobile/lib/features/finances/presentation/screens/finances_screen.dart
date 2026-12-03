import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../households/application/household_providers.dart';
import '../../application/finance_providers.dart';
import '../../domain/entities/finance.dart';
import '../../domain/finance_rules.dart';
import '../finance_messages.dart';
import '../widgets/finance_widgets.dart';

/// Resumen financiero mensual del hogar activo.
class FinancesScreen extends ConsumerWidget {
  const FinancesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final data = ref.watch(financeDataProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.financesTitle)),
      floatingActionButton: switch (data) {
        AsyncData(value: final FinanceData d) when d.accounts.isNotEmpty =>
          FloatingActionButton.extended(
            onPressed: () => showTransactionForm(context, ref, d),
            icon: const Icon(LucideIcons.plus),
            label: Text(l10n.addTransaction),
          ),
        _ => null,
      },
      body: SafeArea(
        child: switch (data) {
          AsyncData(value: final FinanceData d) when d.accounts.isEmpty =>
            VivEmptyState(
              icon: LucideIcons.wallet,
              title: l10n.financeNoAccountTitle,
              message: l10n.financeNoAccountMessage,
              actionLabel: l10n.addAccount,
              onAction: () => showAccountForm(context, ref),
            ),
          AsyncData(value: final FinanceData d) => _Overview(data: d),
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

class _Overview extends ConsumerWidget {
  const _Overview({required this.data});

  final FinanceData data;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final viv = context.vivColors;
    final currency = ref.watch(activeHouseholdProvider)?.currencyCode ?? 'USD';
    final month = ref.watch(selectedMonthProvider);
    final budgets = ref.watch(monthBudgetsProvider).value ?? const <Budget>[];
    final summary = monthSummary(data.transactions, month);
    final byCategory = spentByCategory(data.transactions, month);
    final recent = data.transactions.take(5).toList();
    String m(int cents) => l10n.money(cents, currency);

    Widget section(String title, Widget child, {VoidCallback? onSeeAll}) =>
        Padding(
          padding: const EdgeInsets.only(top: VivSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              VivSectionHeader(
                title: title,
                actionLabel: onSeeAll == null ? null : l10n.seeAll,
                onAction: onSeeAll,
              ),
              const SizedBox(height: VivSpacing.sm),
              child,
            ],
          ),
        );

    Widget figure(String label, String value, {Color? color}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.bodySmall?.copyWith(color: viv.textSecondary)),
        Text(value, style: text.titleMedium?.copyWith(color: color)),
      ],
    );

    final exceeded = [
      for (final b in budgets)
        if ((byCategory[b.categoryId] ?? 0) > b.cents) b,
    ];

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: VivSize.maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            VivSpacing.screenGutter,
            0,
            VivSpacing.screenGutter,
            96,
          ),
          children: [
            const MonthSwitcher(),
            VivCard(
              tone: VivCardTone.tonal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Wrap(
                    spacing: VivSpacing.xl,
                    runSpacing: VivSpacing.md,
                    alignment: WrapAlignment.spaceBetween,
                    children: [
                      figure(
                        l10n.income,
                        m(summary.incomeCents),
                        color: viv.success,
                      ),
                      figure(l10n.expenses, m(summary.expenseCents)),
                      figure(l10n.balance, m(summary.balanceCents)),
                    ],
                  ),
                  const SizedBox(height: VivSpacing.md),
                  Text(
                    l10n.financesScopeNote,
                    style: text.bodySmall?.copyWith(color: viv.textSecondary),
                  ),
                ],
              ),
            ),
            for (final b in exceeded)
              Padding(
                padding: const EdgeInsets.only(top: VivSpacing.md),
                child: VivNotice(
                  tone: VivNoticeTone.warning,
                  message: l10n.budgetExceeded(
                    m((byCategory[b.categoryId] ?? 0) - b.cents),
                    l10n.categoryName(data.category(b.categoryId)),
                  ),
                ),
              ),
            section(
              l10n.budgetsTitle,
              onSeeAll: () => context.push(AppRoutes.financeBudgets),
              budgets.isEmpty
                  ? VivNotice(message: l10n.budgetsEmpty)
                  : VivCard(
                      child: Column(
                        spacing: VivSpacing.lg,
                        children: [
                          for (final b in budgets)
                            VivProgressBar(
                              value: budgetUsage(
                                byCategory[b.categoryId] ?? 0,
                                b.cents,
                              ).clamp(0, 1),
                              label: l10n.categoryName(
                                data.category(b.categoryId),
                              ),
                              valueLabel: l10n.budgetUsage(
                                m(byCategory[b.categoryId] ?? 0),
                                m(b.cents),
                              ),
                            ),
                        ],
                      ),
                    ),
            ),
            section(
              l10n.spendingByCategory,
              byCategory.isEmpty
                  ? VivNotice(message: l10n.noExpensesThisMonth)
                  : VivCard(
                      padding: const EdgeInsets.symmetric(
                        vertical: VivSpacing.xs,
                      ),
                      child: Column(
                        children: [
                          for (final e in byCategory.entries)
                            VivListTile(
                              icon: categoryIcon(data.category(e.key)),
                              title: l10n.categoryName(data.category(e.key)),
                              subtitle: m(e.value),
                            ),
                        ],
                      ),
                    ),
            ),
            section(
              l10n.recentTransactions,
              onSeeAll: () => context.push(AppRoutes.financeTransactions),
              recent.isEmpty
                  ? VivNotice(message: l10n.noTransactions)
                  : VivCard(
                      padding: const EdgeInsets.symmetric(
                        vertical: VivSpacing.xs,
                      ),
                      child: Column(
                        children: [
                          for (final t in recent)
                            TransactionTile(
                              tx: t,
                              data: data,
                              currency: currency,
                            ),
                        ],
                      ),
                    ),
            ),
            const SizedBox(height: VivSpacing.xl),
            VivCard(
              padding: const EdgeInsets.symmetric(vertical: VivSpacing.xs),
              child: Column(
                children: [
                  VivListTile(
                    icon: LucideIcons.wallet,
                    title: l10n.accountsTitle,
                    showChevron: true,
                    onTap: () => context.push(AppRoutes.financeAccounts),
                  ),
                  VivListTile(
                    icon: LucideIcons.repeat,
                    title: l10n.recurringTitle,
                    showChevron: true,
                    onTap: () => context.push(AppRoutes.financeRecurring),
                  ),
                  VivListTile(
                    icon: LucideIcons.scale,
                    title: l10n.balancesTitle,
                    showChevron: true,
                    onTap: () => context.push(AppRoutes.financeBalances),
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
