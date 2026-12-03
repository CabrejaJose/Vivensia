import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/integrations/automation_bridge.dart';
import '../../../../core/contracts/shopping_list_sink.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/automations_providers.dart';
import '../../domain/entities/automation.dart';
import '../../domain/repositories/automations_repository.dart';

/// Automatizaciones entre módulos del hogar e historial reciente.
class AutomationsScreen extends ConsumerWidget {
  const AutomationsScreen({super.key});

  String _titleOf(AppLocalizations l10n, AutomationRuleKey key) => switch (key) {
    AutomationRuleKey.cleaningToPoints => l10n.ruleCleaningToPointsTitle,
    AutomationRuleKey.maintenanceToPoints => l10n.ruleMaintenanceToPointsTitle,
    AutomationRuleKey.maintenanceToCalendar =>
      l10n.ruleMaintenanceToCalendarTitle,
    AutomationRuleKey.pantryLowToShopping => l10n.rulePantryLowToShoppingTitle,
  };

  String _descOf(AppLocalizations l10n, AutomationRuleKey key) => switch (key) {
    AutomationRuleKey.cleaningToPoints => l10n.ruleCleaningToPointsDesc,
    AutomationRuleKey.maintenanceToPoints => l10n.ruleMaintenanceToPointsDesc,
    AutomationRuleKey.maintenanceToCalendar =>
      l10n.ruleMaintenanceToCalendarDesc,
    AutomationRuleKey.pantryLowToShopping => l10n.rulePantryLowToShoppingDesc,
  };

  IconData _iconOf(AutomationRuleKey key) => switch (key) {
    AutomationRuleKey.cleaningToPoints => LucideIcons.sprayCan,
    AutomationRuleKey.maintenanceToPoints => LucideIcons.wrench,
    AutomationRuleKey.maintenanceToCalendar => LucideIcons.calendarDays,
    AutomationRuleKey.pantryLowToShopping => LucideIcons.shoppingCart,
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rulesAsync = ref.watch(automationRulesProvider);
    final runsAsync = ref.watch(automationRunsProvider);
    final text = Theme.of(context).textTheme;
    final viv = context.vivColors;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.automationsTitle)),
      body: SafeArea(
        child: switch (rulesAsync) {
          AsyncData(:final value) => Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: VivSize.maxContentWidth,
              ),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  VivSpacing.screenGutter,
                  VivSpacing.sm,
                  VivSpacing.screenGutter,
                  VivSpacing.xxl,
                ),
                children: [
                  VivSectionHeader(title: l10n.automationsRulesSection),
                  const SizedBox(height: VivSpacing.sm),
                  VivCard(
                    padding: const EdgeInsets.symmetric(
                      vertical: VivSpacing.xs,
                    ),
                    child: Column(
                      children: [
                        for (final rule in value)
                          SwitchListTile(
                            secondary: Icon(_iconOf(rule.key)),
                            title: Text(_titleOf(l10n, rule.key)),
                            subtitle: Text(_descOf(l10n, rule.key)),
                            value: rule.enabled,
                            onChanged: (enabled) async {
                              final messenger = ScaffoldMessenger.of(context);
                              try {
                                await ref
                                    .read(automationsActionsProvider)
                                    .toggleRule(rule.key, enabled);
                              } on AutomationsFailure {
                                messenger.showSnackBar(
                                  SnackBar(
                                    content: Text(l10n.automationsError),
                                  ),
                                );
                              }
                            },
                          ),
                      ],
                    ),
                  ),
                  if (value.any(
                    (r) =>
                        r.key == AutomationRuleKey.pantryLowToShopping &&
                        r.enabled,
                  )) ...[
                    const SizedBox(height: VivSpacing.md),
                    VivButton(
                      label: l10n.automationsRestockNow,
                      icon: LucideIcons.shoppingCart,
                      variant: VivButtonVariant.secondary,
                      expand: true,
                      onPressed: () async {
                        final messenger = ScaffoldMessenger.of(context);
                        try {
                          final listName = await ref
                              .read(restockLowAutomationProvider)();
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                listName == null
                                    ? l10n.automationsRestockNothing
                                    : l10n.addedToShopping(listName),
                              ),
                            ),
                          );
                        } on ShoppingSinkFailure catch (e) {
                          messenger.showSnackBar(
                            SnackBar(
                              content: Text(
                                e == ShoppingSinkFailure.noList
                                    ? l10n.noShoppingList
                                    : l10n.automationsError,
                              ),
                            ),
                          );
                        }
                      },
                    ),
                  ],
                  const SizedBox(height: VivSpacing.xl),
                  VivSectionHeader(title: l10n.automationsRunsSection),
                  const SizedBox(height: VivSpacing.sm),
                  switch (runsAsync) {
                    AsyncData(value: final runs) when runs.isEmpty => VivCard(
                      child: Text(
                        l10n.automationsRunsEmpty,
                        style: text.bodyMedium?.copyWith(
                          color: viv.textSecondary,
                        ),
                      ),
                    ),
                    AsyncData(value: final runs) => VivCard(
                      padding: const EdgeInsets.symmetric(
                        vertical: VivSpacing.xs,
                      ),
                      child: Column(
                        children: [
                          for (final run in runs.take(15))
                            VivListTile(
                              icon: _iconOf(run.ruleKey),
                              title: run.summary,
                              subtitle:
                                  '${_titleOf(l10n, run.ruleKey)} · ${DateFormat.MMMd(l10n.localeName).add_Hm().format(run.createdAt)}',
                            ),
                        ],
                      ),
                    ),
                    AsyncError() => VivErrorState(
                      title: l10n.errorGenericTitle,
                      message: l10n.errorGenericMessage,
                      retryLabel: l10n.retry,
                      onRetry: () => ref.invalidate(automationRunsProvider),
                    ),
                    _ => const VivSkeletonListTile(),
                  },
                ],
              ),
            ),
          ),
          AsyncError() => VivErrorState(
            title: l10n.errorGenericTitle,
            message: l10n.errorGenericMessage,
            retryLabel: l10n.retry,
            onRetry: () => ref.invalidate(automationRulesProvider),
          ),
          _ => VivLoadingState(label: l10n.loading),
        },
      ),
    );
  }
}
