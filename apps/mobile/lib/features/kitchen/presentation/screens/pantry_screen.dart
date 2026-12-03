import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/clock.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/kitchen_providers.dart';
import '../../domain/entities/kitchen.dart';
import '../../domain/kitchen_rules.dart';
import '../../domain/repositories/kitchen_repository.dart';
import '../kitchen_messages.dart';
import '../widgets/kitchen_forms.dart';

/// Despensa: existencias por ubicación con avisos de caducidad y reposición.
class PantryScreen extends ConsumerWidget {
  const PantryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(pantryProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.pantryTitle)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () => showPantryForm(context, ref),
        icon: const Icon(LucideIcons.plus),
        label: Text(l10n.addPantryItem),
      ),
      body: SafeArea(
        child: switch (items) {
          AsyncData(:final value) when value.isEmpty => VivEmptyState(
            icon: LucideIcons.archive,
            title: l10n.pantryEmptyTitle,
            message: l10n.pantryEmptyMessage,
            actionLabel: l10n.addPantryItem,
            onAction: () => showPantryForm(context, ref),
          ),
          AsyncData(:final value) => _PantryContent(items: value),
          AsyncError() => VivErrorState(
            title: l10n.errorGenericTitle,
            message: l10n.errorGenericMessage,
            retryLabel: l10n.retry,
            onRetry: () => ref.invalidate(pantryProvider),
          ),
          _ => VivLoadingState(label: l10n.loading),
        },
      ),
    );
  }
}

class _PantryContent extends ConsumerWidget {
  const _PantryContent({required this.items});

  final List<PantryItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final alerts = items.where((i) => pantryAlertOf(i, today) != null).toList();
    final low = items
        .where((i) => pantryAlertOf(i, today) == PantryAlert.low)
        .toList();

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
            if (alerts.isNotEmpty) ...[
              VivNotice(
                message: l10n.pantryAlertsSummary(alerts.length),
                tone: VivNoticeTone.warning,
              ),
              const SizedBox(height: VivSpacing.sm),
            ],
            if (low.isNotEmpty)
              VivButton(
                label: l10n.restockLow,
                icon: LucideIcons.shoppingCart,
                variant: VivButtonVariant.secondary,
                expand: true,
                onPressed: () => sendToShopping(context, ref, [
                  for (final p in low) Ingredient(p.name, unit: p.unit),
                ]),
              ),
            for (final location in PantryLocation.values)
              if (items.any((i) => i.location == location)) ...[
                const SizedBox(height: VivSpacing.xl),
                VivSectionHeader(title: l10n.pantryLocation(location)),
                const SizedBox(height: VivSpacing.sm),
                VivCard(
                  padding: const EdgeInsets.symmetric(vertical: VivSpacing.xs),
                  child: Column(
                    children: [
                      for (final item in items.where(
                        (i) => i.location == location,
                      ))
                        _PantryTile(item: item, today: today),
                    ],
                  ),
                ),
              ],
          ],
        ),
      ),
    );
  }
}

class _PantryTile extends ConsumerWidget {
  const _PantryTile({required this.item, required this.today});

  final PantryItem item;
  final DateTime today;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final viv = context.vivColors;
    final alert = pantryAlertOf(item, today);
    Future<void> adjust(double delta) async {
      try {
        await ref.read(kitchenActionsProvider).adjustQuantity(item, delta);
      } on KitchenFailure {
        if (context.mounted) showKitchenError(context);
      }
    }

    return InkWell(
      onTap: () => showPantryForm(context, ref, item: item),
      child: Padding(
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
                  Text(item.name, style: text.bodyLarge),
                  Text(
                    l10n.quantity(item.quantity, item.unit),
                    style: text.bodySmall?.copyWith(color: viv.textSecondary),
                  ),
                  if (alert != null)
                    VivBadge(
                      label: l10n.pantryAlertLabel(item, today)!,
                      tone: pantryAlertTone(alert),
                    ),
                ],
              ),
            ),
            IconButton(
              tooltip: l10n.decreaseQuantity,
              icon: const Icon(LucideIcons.minus),
              onPressed: item.quantity > 0 ? () => adjust(-1) : null,
            ),
            IconButton(
              tooltip: l10n.increaseQuantity,
              icon: const Icon(LucideIcons.plus),
              onPressed: () => adjust(1),
            ),
          ],
        ),
      ),
    );
  }
}
