import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/clock.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../households/application/household_providers.dart';
import '../../application/maintenance_providers.dart';
import '../../domain/entities/maintenance.dart';
import '../../domain/maintenance_rules.dart';
import '../../domain/repositories/maintenance_repository.dart';
import '../maintenance_messages.dart';
import '../widgets/maintenance_forms.dart';

/// Detalle de una revisión: estado, historial y gasto total.
class MaintenanceDetailScreen extends ConsumerWidget {
  const MaintenanceDetailScreen({required this.taskId, super.key});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final tasks = ref.watch(maintenanceTasksProvider);
    final assets = ref.watch(homeAssetsProvider).value ?? const <HomeAsset>[];
    final task = tasks.value?.where((t) => t.id == taskId).firstOrNull;

    if (tasks.isLoading && task == null) {
      return Scaffold(
        appBar: AppBar(),
        body: VivLoadingState(label: l10n.loading),
      );
    }
    if (task == null) {
      return Scaffold(
        appBar: AppBar(),
        body: VivEmptyState(
          icon: LucideIcons.wrench,
          title: l10n.routeNotFoundTitle,
          message: l10n.errorGenericMessage,
        ),
      );
    }

    final asset = task.assetId == null
        ? null
        : assets.where((a) => a.id == task.assetId).firstOrNull;
    final logs = ref.watch(maintenanceLogsProvider(taskId));
    final currency =
        ref.watch(activeHouseholdProvider)?.currencyCode ?? 'EUR';
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final status = maintenanceStatusOf(task, today);

    return Scaffold(
      appBar: AppBar(
        title: Text(task.title),
        actions: [
          IconButton(
            tooltip: l10n.editMaintenanceTask,
            icon: const Icon(LucideIcons.pencil),
            onPressed: () => showMaintenanceTaskForm(
              context,
              ref,
              task: task,
              assets: assets,
            ),
          ),
          IconButton(
            tooltip: l10n.deleteMaintenanceTask,
            icon: const Icon(LucideIcons.trash2),
            onPressed: () async {
              final confirm = await showVivConfirmDialog(
                context,
                title: l10n.deleteMaintenanceTaskConfirm(task.title),
                message: l10n.deleteMaintenanceTaskMessage,
                confirmLabel: l10n.delete,
                cancelLabel: l10n.cancel,
                destructive: true,
              );
              if (!confirm || !context.mounted) return;
              try {
                await ref.read(maintenanceActionsProvider).deleteTask(task.id);
                if (context.mounted) context.pop();
              } on MaintenanceFailure {
                if (context.mounted) showMaintenanceError(context);
              }
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: VivSize.maxContentWidth,
            ),
            child: ListView(
              padding: const EdgeInsets.all(VivSpacing.screenGutter),
              children: [
                VivCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: VivSpacing.sm,
                    children: [
                      VivBadge(
                        label: l10n.maintenanceStatusLabel(task, today),
                        tone: maintenanceStatusTone(status),
                      ),
                      Text(
                        [
                          if (asset != null) asset.name,
                          l10n.maintenanceFrequency(task.intervalMonths),
                        ].join(' · '),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: context.vivColors.textSecondary,
                        ),
                      ),
                      if (task.notes != null)
                        Text(
                          task.notes!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: VivSpacing.lg),
                VivButton(
                  label: l10n.logMaintenanceDone,
                  icon: LucideIcons.check,
                  expand: true,
                  onPressed: () =>
                      showLogMaintenanceForm(context, ref, task: task),
                ),
                const SizedBox(height: VivSpacing.xl),
                VivSectionHeader(title: l10n.maintenanceHistoryTitle),
                const SizedBox(height: VivSpacing.sm),
                switch (logs) {
                  AsyncData(:final value) when value.isEmpty => VivCard(
                    child: Text(
                      l10n.maintenanceHistoryEmpty,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: context.vivColors.textSecondary,
                      ),
                    ),
                  ),
                  AsyncData(:final value) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: VivSpacing.md,
                    children: [
                      if (totalCostCents(value) > 0)
                        VivNotice(
                          message: l10n.maintenanceTotalSpent(
                            l10n.maintenanceMoney(
                              totalCostCents(value),
                              currency,
                            ),
                          ),
                          tone: VivNoticeTone.info,
                        ),
                      VivCard(
                        padding: const EdgeInsets.symmetric(
                          vertical: VivSpacing.xs,
                        ),
                        child: Column(
                          children: [
                            for (final log in value)
                              _LogTile(
                                taskId: task.id,
                                log: log,
                                currency: currency,
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  AsyncError() => VivErrorState(
                    title: l10n.errorGenericTitle,
                    message: l10n.errorGenericMessage,
                    retryLabel: l10n.retry,
                    onRetry: () =>
                        ref.invalidate(maintenanceLogsProvider(taskId)),
                  ),
                  _ => VivLoadingState(label: l10n.loading),
                },
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _LogTile extends ConsumerWidget {
  const _LogTile({
    required this.taskId,
    required this.log,
    required this.currency,
  });

  final String taskId;
  final MaintenanceLog log;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final viv = context.vivColors;

    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        VivSpacing.lg,
        VivSpacing.sm,
        VivSpacing.xs,
        VivSpacing.sm,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: VivSpacing.xs / 2,
              children: [
                Text(l10n.maintenanceDate(log.doneOn), style: text.bodyLarge),
                if (log.costCents != null)
                  Text(
                    l10n.maintenanceMoney(log.costCents!, currency),
                    style: text.labelLarge?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                if (log.note != null)
                  Text(
                    log.note!,
                    style: text.bodySmall?.copyWith(color: viv.textSecondary),
                  ),
              ],
            ),
          ),
          IconButton(
            tooltip: l10n.maintenanceDeleteLog,
            icon: const Icon(LucideIcons.trash2),
            onPressed: () async {
              try {
                await ref
                    .read(maintenanceActionsProvider)
                    .deleteLog(taskId: taskId, logId: log.id);
              } on MaintenanceFailure {
                if (context.mounted) showMaintenanceError(context);
              }
            },
          ),
        ],
      ),
    );
  }
}
