import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/utils/money.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../households/application/household_providers.dart';
import '../../application/shopping_providers.dart';
import '../../domain/entities/shopping.dart';
import '../../domain/repositories/shopping_repository.dart';
import '../../domain/shopping_rules.dart';
import '../shopping_messages.dart';
import '../widgets/shopping_item_form.dart';

/// Pestaña Compras: lista colaborativa en tiempo real.
class ShoppingScreen extends ConsumerWidget {
  const ShoppingScreen({super.key});

  Future<void> _createList(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final name = await askListName(context, title: l10n.newList);
    if (name == null) return;
    try {
      await ref.read(shoppingActionsProvider).createList(name);
    } on ShoppingFailure {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.shoppingError)));
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lists = ref.watch(shoppingListsProvider);
    final active = ref.watch(activeListProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(active?.name ?? l10n.shoppingTitle),
        actions: [
          IconButton(
            tooltip: l10n.loyaltyCards,
            icon: const Icon(LucideIcons.creditCard),
            onPressed: () => context.push(AppRoutes.loyaltyCards),
          ),
          if (active != null)
            IconButton(
              tooltip: l10n.listOptions,
              icon: const Icon(LucideIcons.ellipsisVertical),
              onPressed: () => _listOptions(context, ref, active),
            ),
        ],
      ),
      body: SafeArea(
        child: switch (lists) {
          AsyncData(:final value) when value.isEmpty => VivEmptyState(
            icon: LucideIcons.listChecks,
            title: l10n.shoppingNoListTitle,
            message: l10n.shoppingNoListMessage,
            actionLabel: l10n.newList,
            onAction: () => _createList(context, ref),
          ),
          AsyncData(:final value) => Column(
            children: [
              if (value.length > 1)
                SizedBox(
                  height: 56,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(
                      horizontal: VivSpacing.screenGutter,
                    ),
                    children: [
                      for (final l in value)
                        Padding(
                          padding: const EdgeInsets.only(right: VivSpacing.sm),
                          child: ChoiceChip(
                            label: Text(l.name),
                            selected: l.id == active?.id,
                            onSelected: (_) => ref
                                .read(selectedListIdProvider.notifier)
                                .select(l.id),
                          ),
                        ),
                    ],
                  ),
                ),
              if (active != null) Expanded(child: _ListBody(list: active)),
            ],
          ),
          AsyncError() => VivErrorState(
            title: l10n.errorGenericTitle,
            message: l10n.errorGenericMessage,
            retryLabel: l10n.retry,
            onRetry: () => ref.invalidate(shoppingListsProvider),
          ),
          _ => VivLoadingState(label: l10n.loading),
        },
      ),
    );
  }

  Future<void> _listOptions(
    BuildContext context,
    WidgetRef ref,
    ShoppingList list,
  ) {
    final l10n = AppLocalizations.of(context);
    final actions = ref.read(shoppingActionsProvider);
    return showVivBottomSheet<void>(
      context,
      title: l10n.listOptions,
      builder: (sheet) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          VivListTile(
            icon: LucideIcons.plus,
            title: l10n.newList,
            onTap: () {
              Navigator.of(sheet).pop();
              _createList(context, ref);
            },
          ),
          VivListTile(
            icon: LucideIcons.pencil,
            title: l10n.renameList,
            onTap: () async {
              Navigator.of(sheet).pop();
              final name = await askListName(
                context,
                initial: list.name,
                title: l10n.renameList,
              );
              if (name != null) await actions.renameList(list.id, name);
            },
          ),
          VivListTile(
            icon: LucideIcons.trash2,
            title: l10n.deleteList,
            onTap: () async {
              Navigator.of(sheet).pop();
              final ok = await showVivConfirmDialog(
                context,
                title: l10n.deleteListConfirmTitle(list.name),
                message: l10n.deleteListConfirmMessage,
                confirmLabel: l10n.delete,
                cancelLabel: l10n.cancel,
                destructive: true,
              );
              if (ok) await actions.deleteList(list.id);
            },
          ),
        ],
      ),
    );
  }
}

class _ListBody extends ConsumerWidget {
  const _ListBody({required this.list});

  final ShoppingList list;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final items = ref.watch(listItemsProvider(list.id));
    final currency = ref.watch(activeHouseholdProvider)?.currencyCode ?? 'USD';
    return Column(
      children: [
        Expanded(
          child: switch (items) {
            AsyncData(:final value) => _Items(
              list: list,
              items: value,
              currency: currency,
            ),
            AsyncError() => VivErrorState(
              title: l10n.errorGenericTitle,
              retryLabel: l10n.retry,
              onRetry: () => ref.invalidate(listItemsProvider(list.id)),
            ),
            _ => VivLoadingState(label: l10n.loading),
          },
        ),
        _AddBar(listId: list.id),
      ],
    );
  }
}

class _Items extends ConsumerWidget {
  const _Items({
    required this.list,
    required this.items,
    required this.currency,
  });

  final ShoppingList list;
  final List<ShoppingItem> items;
  final String currency;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final locale = l10n.localeName;
    final groups = groupByAisle(items);
    final checked = items.where((i) => i.isChecked).toList();
    final pending = items.length - checked.length;
    final estimate = estimatedCents(items);
    final actions = ref.read(shoppingActionsProvider);

    if (items.isEmpty) {
      return VivEmptyState(
        icon: LucideIcons.shoppingCart,
        title: l10n.shoppingEmptyTitle,
        message: l10n.shoppingEmptyMessage,
      );
    }

    Widget tile(ShoppingItem i) {
      final details = [
        formatQuantity(i.quantity, i.unit, locale),
        if (i.lineCents != null) Money(i.lineCents!, currency).format(locale),
        if (i.note != null && i.note!.isNotEmpty) i.note!,
      ].where((s) => s.isNotEmpty).join(' · ');
      return ListTile(
        onTap: () => showItemForm(context, ref, item: i, currency: currency),
        leading: Checkbox(
          value: i.isChecked,
          semanticLabel: i.isChecked ? l10n.uncheckItem : l10n.checkItem,
          onChanged: (_) => actions.toggle(i),
        ),
        title: Text(
          i.name,
          style: i.isChecked
              ? TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: context.vivColors.textSecondary,
                )
              : null,
        ),
        subtitle: details.isEmpty ? null : Text(details),
      );
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        VivSpacing.screenGutter,
        0,
        VivSpacing.screenGutter,
        VivSpacing.xl,
      ),
      children: [
        VivCard(
          tone: VivCardTone.tonal,
          child: VivListTileContent(
            icon: LucideIcons.shoppingCart,
            title: l10n.shoppingPending(pending),
            subtitle: estimate > 0
                ? l10n.shoppingEstimate(
                    Money(estimate, currency).format(locale),
                  )
                : l10n.shoppingEstimateUnknown,
          ),
        ),
        for (final entry in groups.entries) ...[
          const SizedBox(height: VivSpacing.lg),
          Row(
            children: [
              Icon(
                aisleIcon(entry.key),
                size: VivSize.iconMd,
                color: context.vivColors.textSecondary,
              ),
              const SizedBox(width: VivSpacing.sm),
              Expanded(child: VivSectionHeader(title: l10n.aisle(entry.key))),
            ],
          ),
          const SizedBox(height: VivSpacing.xs),
          VivCard(
            padding: const EdgeInsets.symmetric(vertical: VivSpacing.xs),
            child: Column(children: [for (final i in entry.value) tile(i)]),
          ),
        ],
        if (checked.isNotEmpty) ...[
          const SizedBox(height: VivSpacing.xl),
          VivSectionHeader(
            title: l10n.shoppingInCart(checked.length),
            actionLabel: l10n.shoppingClearChecked,
            onAction: () => actions.clearChecked(list.id),
          ),
          VivCard(
            padding: const EdgeInsets.symmetric(vertical: VivSpacing.xs),
            child: Column(children: [for (final i in checked) tile(i)]),
          ),
        ],
      ],
    );
  }
}

class _AddBar extends ConsumerStatefulWidget {
  const _AddBar({required this.listId});

  final String listId;

  @override
  ConsumerState<_AddBar> createState() => _AddBarState();
}

class _AddBarState extends ConsumerState<_AddBar> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _add(String name) async {
    if (validateShoppingName(name) != null) return;
    final l10n = AppLocalizations.of(context);
    try {
      await ref.read(shoppingActionsProvider).addByName(widget.listId, name);
      _controller.clear();
    } on ShoppingFailure {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.shoppingError)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final frequent =
        ref.watch(frequentProductsProvider).value ?? const <Product>[];
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.surface,
        border: Border(top: BorderSide(color: scheme.outlineVariant)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          VivSpacing.screenGutter,
          VivSpacing.sm,
          VivSpacing.screenGutter,
          VivSpacing.sm,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (frequent.isNotEmpty)
              SizedBox(
                height: 48,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.only(right: VivSpacing.sm),
                        child: Text(
                          l10n.shoppingFrequent,
                          style: Theme.of(context).textTheme.labelMedium,
                        ),
                      ),
                    ),
                    for (final p in frequent)
                      Padding(
                        padding: const EdgeInsets.only(right: VivSpacing.sm),
                        child: ActionChip(
                          avatar: Icon(
                            aisleIcon(p.category),
                            size: VivSize.iconSm,
                          ),
                          label: Text(p.name),
                          onPressed: () => _add(p.name),
                        ),
                      ),
                  ],
                ),
              ),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    focusNode: _focus,
                    textInputAction: TextInputAction.done,
                    textCapitalization: TextCapitalization.sentences,
                    decoration: InputDecoration(
                      hintText: l10n.shoppingAddHint,
                      prefixIcon: const Icon(
                        LucideIcons.plus,
                        size: VivSize.iconMd,
                      ),
                    ),
                    onSubmitted: (v) async {
                      await _add(v);
                      _focus.requestFocus();
                    },
                  ),
                ),
                const SizedBox(width: VivSpacing.sm),
                IconButton.filled(
                  tooltip: l10n.shoppingAddAction,
                  onPressed: () => _add(_controller.text),
                  icon: const Icon(LucideIcons.arrowUp),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
