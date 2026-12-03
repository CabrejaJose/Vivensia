import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/assistant_providers.dart';
import '../../domain/entities/assistant_message.dart';

/// Asistente del hogar: funciona sin depender de IA y está preparado para
/// conectar un proveedor conversacional en servidor.
class AssistantScreen extends ConsumerStatefulWidget {
  const AssistantScreen({super.key});

  @override
  ConsumerState<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends ConsumerState<AssistantScreen> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _submit([String? preset]) async {
    final text = (preset ?? _input.text).trim();
    if (text.isEmpty) return;
    if (preset == null) _input.clear();
    await ref.read(assistantChatProvider.notifier).send(text);
  }

  String _replyText(AppLocalizations l10n, AssistantTopic topic) =>
      switch (topic) {
        AssistantTopic.cleaning => l10n.assistantReplyCleaning,
        AssistantTopic.shopping => l10n.assistantReplyShopping,
        AssistantTopic.finances => l10n.assistantReplyFinances,
        AssistantTopic.calendar => l10n.assistantReplyCalendar,
        AssistantTopic.kitchen => l10n.assistantReplyKitchen,
        AssistantTopic.maintenance => l10n.assistantReplyMaintenance,
        AssistantTopic.documents => l10n.assistantReplyDocuments,
        AssistantTopic.general => l10n.assistantReplyGeneral,
      };

  (String route, String label)? _actionOf(
    AppLocalizations l10n,
    AssistantTopic? topic,
  ) => switch (topic) {
    AssistantTopic.cleaning => (AppRoutes.tasks, l10n.moduleCleaning),
    AssistantTopic.shopping => (AppRoutes.shopping, l10n.moduleShopping),
    AssistantTopic.finances => (AppRoutes.finances, l10n.moduleFinances),
    AssistantTopic.calendar => (AppRoutes.agenda, l10n.moduleCalendar),
    AssistantTopic.kitchen => (AppRoutes.recipes, l10n.moduleRecipes),
    AssistantTopic.maintenance => (
      AppRoutes.maintenance,
      l10n.moduleMaintenance,
    ),
    AssistantTopic.documents => (AppRoutes.documents, l10n.moduleDocuments),
    AssistantTopic.general || null => null,
  };

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final messages = ref.watch(assistantChatProvider);
    final quickPrompts = [
      (l10n.assistantQuickToday, LucideIcons.sparkles),
      (l10n.assistantQuickCleaning, LucideIcons.sprayCan),
      (l10n.assistantQuickShopping, LucideIcons.shoppingCart),
      (l10n.assistantQuickKitchen, LucideIcons.chefHat),
      (l10n.assistantQuickMaintenance, LucideIcons.wrench),
    ];

    return Scaffold(
      appBar: AppBar(title: Text(l10n.assistantTitle)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: VivSize.maxContentWidth,
            ),
            child: Column(
              children: [
                Expanded(
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(
                      VivSpacing.screenGutter,
                      VivSpacing.sm,
                      VivSpacing.screenGutter,
                      VivSpacing.lg,
                    ),
                    children: [
                      VivNotice(
                        message: l10n.assistantOfflineNotice,
                        tone: VivNoticeTone.info,
                      ),
                      const SizedBox(height: VivSpacing.md),
                      Wrap(
                        spacing: VivSpacing.sm,
                        runSpacing: VivSpacing.sm,
                        children: [
                          for (final (label, icon) in quickPrompts)
                            ActionChip(
                              avatar: Icon(icon, size: 16),
                              label: Text(label),
                              onPressed: () => _submit(label),
                            ),
                        ],
                      ),
                      const SizedBox(height: VivSpacing.lg),
                      if (messages.isEmpty)
                        VivCard(
                          tone: VivCardTone.tonal,
                          child: Text(
                            l10n.assistantWelcome,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        )
                      else
                        for (final m in messages) ...[
                          _MessageBubble(
                            isUser: m.role == AssistantRole.user,
                            body:
                                m.text ??
                                _replyText(
                                  l10n,
                                  m.topic ?? AssistantTopic.general,
                                ),
                            action: m.role == AssistantRole.assistant
                                ? _actionOf(l10n, m.topic)
                                : null,
                          ),
                          const SizedBox(height: VivSpacing.md),
                        ],
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    VivSpacing.screenGutter,
                    VivSpacing.xs,
                    VivSpacing.screenGutter,
                    VivSpacing.md,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: VivTextField(
                          label: l10n.assistantInputHint,
                          controller: _input,
                          textInputAction: TextInputAction.send,
                          onSubmitted: (_) => _submit(),
                        ),
                      ),
                      const SizedBox(width: VivSpacing.sm),
                      IconButton.filled(
                        tooltip: l10n.assistantSend,
                        icon: const Icon(LucideIcons.send),
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({
    required this.isUser,
    required this.body,
    this.action,
  });

  final bool isUser;
  final String body;
  final (String route, String label)? action;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return Align(
      alignment: isUser
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: VivCard(
        tone: isUser ? VivCardTone.tonal : VivCardTone.surface,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: VivSpacing.sm,
          children: [
            Text(
              body,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: isUser ? scheme.onPrimaryContainer : null,
              ),
            ),
            if (action != null)
              VivButton(
                label: l10n.assistantOpenAction(action!.$2),
                variant: VivButtonVariant.secondary,
                onPressed: () {
                  final route = action!.$1;
                  if (route == AppRoutes.tasks ||
                      route == AppRoutes.shopping ||
                      route == AppRoutes.agenda) {
                    context.go(route);
                  } else {
                    context.push(route);
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}
