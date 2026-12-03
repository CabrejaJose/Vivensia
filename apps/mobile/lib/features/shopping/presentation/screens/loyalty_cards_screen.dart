import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/shopping_providers.dart';
import '../../domain/repositories/shopping_repository.dart';
import '../../domain/shopping_rules.dart';

/// Tarjetas de fidelidad del hogar (número copiable).
class LoyaltyCardsScreen extends ConsumerWidget {
  const LoyaltyCardsScreen({super.key});

  Future<void> _add(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final formKey = GlobalKey<FormState>();
    final store = TextEditingController();
    final number = TextEditingController();
    final holder = TextEditingController();
    return showVivBottomSheet<void>(
      context,
      title: l10n.addLoyaltyCard,
      builder: (sheet) => SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: VivSpacing.lg,
            children: [
              VivTextField(
                label: l10n.storeLabel,
                controller: store,
                prefixIcon: LucideIcons.store,
                validator: (v) => validateShoppingName(v ?? '', max: 60) == null
                    ? null
                    : l10n.errorNameRequired2,
              ),
              VivTextField(
                label: l10n.cardNumberLabel,
                controller: number,
                prefixIcon: LucideIcons.creditCard,
                inputFormatters: [LengthLimitingTextInputFormatter(64)],
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? l10n.errorNameRequired2 : null,
              ),
              VivTextField(
                label: l10n.holderLabel,
                controller: holder,
                prefixIcon: LucideIcons.user,
              ),
              VivButton(
                label: l10n.save,
                expand: true,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  Navigator.of(sheet).pop();
                  try {
                    await ref
                        .read(shoppingActionsProvider)
                        .addLoyaltyCard(
                          store: store.text,
                          cardNumber: number.text,
                          holderName: holder.text.trim().isEmpty
                              ? null
                              : holder.text,
                        );
                  } on ShoppingFailure {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(l10n.shoppingError)),
                      );
                    }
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
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final cards = ref.watch(loyaltyCardsProvider);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.loyaltyCards)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _add(context, ref),
        icon: const Icon(LucideIcons.plus),
        label: Text(l10n.addLoyaltyCard),
      ),
      body: SafeArea(
        child: switch (cards) {
          AsyncData(:final value) when value.isEmpty => VivEmptyState(
            icon: LucideIcons.creditCard,
            title: l10n.loyaltyCards,
            message: l10n.loyaltyEmpty,
          ),
          AsyncData(:final value) => ListView(
            padding: const EdgeInsets.fromLTRB(
              VivSpacing.screenGutter,
              0,
              VivSpacing.screenGutter,
              96,
            ),
            children: [
              for (final c in value) ...[
                VivCard(
                  tone: VivCardTone.tonal,
                  onTap: () async {
                    await Clipboard.setData(ClipboardData(text: c.cardNumber));
                    if (context.mounted) {
                      ScaffoldMessenger.of(
                        context,
                      ).showSnackBar(SnackBar(content: Text(l10n.cardCopied)));
                    }
                  },
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(c.store, style: text.titleMedium),
                            const SizedBox(height: VivSpacing.sm),
                            Text(
                              c.cardNumber,
                              style: text.headlineSmall?.copyWith(
                                letterSpacing: 2,
                              ),
                            ),
                            if (c.holderName != null) Text(c.holderName!),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: l10n.deleteCard,
                        icon: const Icon(LucideIcons.trash2),
                        onPressed: () => ref
                            .read(shoppingActionsProvider)
                            .deleteLoyaltyCard(c.id),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: VivSpacing.md),
              ],
            ],
          ),
          AsyncError() => VivErrorState(
            title: l10n.errorGenericTitle,
            retryLabel: l10n.retry,
            onRetry: () => ref.invalidate(loyaltyCardsProvider),
          ),
          _ => VivLoadingState(label: l10n.loading),
        },
      ),
    );
  }
}
