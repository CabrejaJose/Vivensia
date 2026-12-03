import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/clock.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/documents_providers.dart';
import '../../domain/documents_rules.dart';
import '../../domain/repositories/documents_repository.dart';
import '../documents_messages.dart';
import '../widgets/document_forms.dart';

/// Detalle de un documento: visibilidad, caducidad, notas y estado del adjunto.
class DocumentDetailScreen extends ConsumerWidget {
  const DocumentDetailScreen({required this.documentId, super.key});

  final String documentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final docs = ref.watch(documentsProvider);
    final doc = docs.value?.where((d) => d.id == documentId).firstOrNull;

    if (docs.isLoading && doc == null) {
      return Scaffold(
        appBar: AppBar(),
        body: VivLoadingState(label: l10n.loading),
      );
    }
    if (doc == null) {
      return Scaffold(
        appBar: AppBar(),
        body: VivEmptyState(
          icon: LucideIcons.fileText,
          title: l10n.routeNotFoundTitle,
          message: l10n.errorGenericMessage,
        ),
      );
    }

    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final expiryStatus = documentExpiryStatusOf(doc, today);
    final expiryLabel = l10n.documentExpiryLabel(doc, today);

    return Scaffold(
      appBar: AppBar(
        title: Text(doc.title),
        actions: [
          IconButton(
            tooltip: l10n.editDocument,
            icon: const Icon(LucideIcons.pencil),
            onPressed: () => showDocumentForm(context, ref, document: doc),
          ),
          IconButton(
            tooltip: l10n.deleteDocument,
            icon: const Icon(LucideIcons.trash2),
            onPressed: () async {
              final confirm = await showVivConfirmDialog(
                context,
                title: l10n.deleteDocumentConfirm(doc.title),
                message: l10n.deleteDocumentMessage,
                confirmLabel: l10n.delete,
                cancelLabel: l10n.cancel,
                destructive: true,
              );
              if (!confirm || !context.mounted) return;
              try {
                await ref
                    .read(documentsActionsProvider)
                    .deleteDocument(doc.id);
                if (context.mounted) context.pop();
              } on DocumentFailure {
                if (context.mounted) showDocumentsError(context);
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
                      Wrap(
                        spacing: VivSpacing.xs,
                        runSpacing: VivSpacing.xs,
                        children: [
                          VivBadge(
                            label: l10n.documentVisibility(doc.visibility),
                            tone: doc.isPrivate
                                ? VivBadgeTone.info
                                : VivBadgeTone.neutral,
                          ),
                          VivBadge(
                            label: l10n.documentCategory(doc.category),
                            tone: VivBadgeTone.neutral,
                          ),
                          if (expiryLabel != null)
                            VivBadge(
                              label: expiryLabel,
                              tone: documentExpiryTone(expiryStatus),
                            ),
                        ],
                      ),
                      if (doc.notes != null)
                        Text(
                          doc.notes!,
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: VivSpacing.xl),
                VivSectionHeader(title: l10n.documentAttachmentTitle),
                const SizedBox(height: VivSpacing.sm),
                VivNotice(
                  message: doc.hasAttachment && doc.sizeBytes != null
                      ? l10n.documentAttachmentReady(
                          formatBytes(doc.sizeBytes!),
                        )
                      : l10n.documentAttachmentPending,
                  tone: VivNoticeTone.info,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
