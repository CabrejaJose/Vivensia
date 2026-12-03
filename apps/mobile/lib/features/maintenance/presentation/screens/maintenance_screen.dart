import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/utils/clock.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/maintenance_providers.dart';
import '../../domain/entities/maintenance.dart';
import '../../domain/maintenance_rules.dart';
import '../maintenance_messages.dart';
import '../widgets/maintenance_forms.dart';

enum _MaintenanceTab { tasks, assets }

/// Mantenimiento: revisiones programadas y equipos con garantías.
class MaintenanceScreen extends ConsumerStatefulWidget {
  const MaintenanceScreen({super.key});

  @override
  ConsumerState<MaintenanceScreen> createState() => _MaintenanceScreenState();
}

class _MaintenanceScreenState extends ConsumerState<MaintenanceScreen> {
  var _tab = _MaintenanceTab.tasks;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tasks = ref.watch(maintenanceTasksProvider);
    final assets = ref.watch(homeAssetsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.maintenanceTitle)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () {
          if (_tab == _MaintenanceTab.tasks) {
            showMaintenanceTaskForm(
              context,
              ref,
              assets: assets.value ?? const [],
            );
          } else {
            showAssetForm(context, ref);
          }
        },
        icon: const Icon(LucideIcons.plus),
        label: Text(
          _tab == _MaintenanceTab.tasks
              ? l10n.addMaintenanceTask
              : l10n.addAsset,
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: VivSize.maxContentWidth,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    VivSpacing.screenGutter,
                    VivSpacing.sm,
                    VivSpacing.screenGutter,
                    VivSpacing.md,
                  ),
                  child: VivChoiceChips<_MaintenanceTab>(
                    selected: _tab,
                    onSelected: (v) => setState(() => _tab = v),
                    options: [
                      VivOption(
                        value: _MaintenanceTab.tasks,
                        label: l10n.maintenanceTabTasks,
                        icon: LucideIcons.wrench,
                      ),
                      VivOption(
                        value: _MaintenanceTab.assets,
                        label: l10n.maintenanceTabAssets,
                        icon: LucideIcons.shieldCheck,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _tab == _MaintenanceTab.tasks
                      ? _TasksBody(tasks: tasks, assets: assets.value ?? const [])
                      : _AssetsBody(assets: assets),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TasksBody extends ConsumerWidget {
  const _TasksBody({required this.tasks, required this.assets});

  final AsyncValue<List<MaintenanceTask>> tasks;
  final List<HomeAsset> assets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final assetById = {for (final a in assets) a.id: a};

    return switch (tasks) {
      AsyncData(:final value) when value.isEmpty => VivEmptyState(
        icon: LucideIcons.wrench,
        title: l10n.maintenanceEmptyTasksTitle,
        message: l10n.maintenanceEmptyTasksMessage,
        actionLabel: l10n.addMaintenanceTask,
        onAction: () => showMaintenanceTaskForm(context, ref, assets: assets),
      ),
      AsyncData(:final value) => ListView(
        padding: const EdgeInsets.fromLTRB(
          VivSpacing.screenGutter,
          0,
          VivSpacing.screenGutter,
          96,
        ),
        children: [
          if (attentionCount(value, today) > 0) ...[
            VivNotice(
              message: l10n.maintenanceAttentionSummary(
                attentionCount(value, today),
              ),
              tone: VivNoticeTone.warning,
            ),
            const SizedBox(height: VivSpacing.lg),
          ],
          VivCard(
            padding: const EdgeInsets.symmetric(vertical: VivSpacing.xs),
            child: Column(
              children: [
                for (final task in value)
                  _TaskTile(
                    task: task,
                    asset: task.assetId == null
                        ? null
                        : assetById[task.assetId],
                    today: today,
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
        onRetry: () => ref.invalidate(maintenanceTasksProvider),
      ),
      _ => VivLoadingState(label: l10n.loading),
    };
  }
}

class _TaskTile extends ConsumerWidget {
  const _TaskTile({
    required this.task,
    required this.asset,
    required this.today,
  });

  final MaintenanceTask task;
  final HomeAsset? asset;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final viv = context.vivColors;
    final status = maintenanceStatusOf(task, today);
    final subtitleParts = [
      if (asset != null) asset!.name,
      l10n.maintenanceFrequency(task.intervalMonths),
    ];

    return InkWell(
      onTap: () => context.push(AppRoutes.maintenanceTask(task.id)),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(
          VivSpacing.lg,
          VivSpacing.md,
          VivSpacing.xs,
          VivSpacing.md,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: VivSpacing.xs,
                children: [
                  Text(task.title, style: text.bodyLarge),
                  Text(
                    subtitleParts.join(' · '),
                    style: text.bodySmall?.copyWith(color: viv.textSecondary),
                  ),
                  VivBadge(
                    label: l10n.maintenanceStatusLabel(task, today),
                    tone: maintenanceStatusTone(status),
                  ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.logMaintenanceDone,
              icon: const Icon(LucideIcons.check),
              onPressed: () => showLogMaintenanceForm(context, ref, task: task),
            ),
          ],
        ),
      ),
    );
  }
}

class _AssetsBody extends ConsumerWidget {
  const _AssetsBody({required this.assets});

  final AsyncValue<List<HomeAsset>> assets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);

    return switch (assets) {
      AsyncData(:final value) when value.isEmpty => VivEmptyState(
        icon: LucideIcons.shieldCheck,
        title: l10n.maintenanceEmptyAssetsTitle,
        message: l10n.maintenanceEmptyAssetsMessage,
        actionLabel: l10n.addAsset,
        onAction: () => showAssetForm(context, ref),
      ),
      AsyncData(:final value) => ListView(
        padding: const EdgeInsets.fromLTRB(
          VivSpacing.screenGutter,
          0,
          VivSpacing.screenGutter,
          96,
        ),
        children: [
          VivCard(
            padding: const EdgeInsets.symmetric(vertical: VivSpacing.xs),
            child: Column(
              children: [
                for (final asset in value)
                  _AssetTile(asset: asset, today: today),
              ],
            ),
          ),
        ],
      ),
      AsyncError() => VivErrorState(
        title: l10n.errorGenericTitle,
        message: l10n.errorGenericMessage,
        retryLabel: l10n.retry,
        onRetry: () => ref.invalidate(homeAssetsProvider),
      ),
      _ => VivLoadingState(label: l10n.loading),
    };
  }
}

class _AssetTile extends ConsumerWidget {
  const _AssetTile({required this.asset, required this.today});

  final HomeAsset asset;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final viv = context.vivColors;
    final warrantyStatus = warrantyStatusOf(asset, today);
    final warrantyLabel = l10n.warrantyLabel(asset, today);
    final meta = [
      l10n.assetCategory(asset.category),
      if (asset.brand != null) asset.brand!,
      if (asset.model != null) asset.model!,
    ].join(' · ');

    return InkWell(
      onTap: () => showAssetForm(context, ref, asset: asset),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: VivSpacing.lg,
          vertical: VivSpacing.md,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: VivSpacing.xs / 2),
              child: Icon(
                assetCategoryIcon(asset.category),
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: VivSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: VivSpacing.xs,
                children: [
                  Text(asset.name, style: text.bodyLarge),
                  Text(
                    meta,
                    style: text.bodySmall?.copyWith(color: viv.textSecondary),
                  ),
                  if (asset.warrantyUntil != null)
                    Text(
                      l10n.warrantyUntil(
                        l10n.maintenanceDate(asset.warrantyUntil!),
                      ),
                      style: text.bodySmall?.copyWith(color: viv.textSecondary),
                    ),
                  if (warrantyLabel != null)
                    VivBadge(
                      label: warrantyLabel,
                      tone: warrantyStatusTone(warrantyStatus),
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
