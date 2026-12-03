import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/utils/clock.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/documents_providers.dart';
import '../../domain/documents_rules.dart';
import '../../domain/entities/document_item.dart';
import '../documents_messages.dart';
import '../widgets/document_forms.dart';

enum _DocFilter { all, shared, private }

/// Documentos del hogar: compartidos y privados con avisos de caducidad.
class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key});

  @override
  ConsumerState<DocumentsScreen> createState() => _DocumentsScreenState();
}

class _DocumentsScreenState extends ConsumerState<DocumentsScreen> {
  var _filter = _DocFilter.all;
  var _query = '';

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final docs = ref.watch(documentsProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.documentsTitle)),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: null,
        onPressed: () async {
          final id = await showDocumentForm(context, ref);
          if (id != null && context.mounted) {
            await context.push(AppRoutes.document(id));
          }
        },
        icon: const Icon(LucideIcons.plus),
        label: Text(l10n.addDocument),
      ),
      body: SafeArea(
        child: switch (docs) {
          AsyncData(:final value) when value.isEmpty => VivEmptyState(
            icon: LucideIcons.fileText,
            title: l10n.documentsEmptyTitle,
            message: l10n.documentsEmptyMessage,
            actionLabel: l10n.addDocument,
            onAction: () => showDocumentForm(context, ref),
          ),
          AsyncData(:final value) => _DocumentsList(
            docs: value,
            filter: _filter,
            query: _query,
            onFilter: (f) => setState(() => _filter = f),
            onQuery: (q) => setState(() => _query = q),
          ),
          AsyncError() => VivErrorState(
            title: l10n.errorGenericTitle,
            message: l10n.errorGenericMessage,
            retryLabel: l10n.retry,
            onRetry: () => ref.invalidate(documentsProvider),
          ),
          _ => VivLoadingState(label: l10n.loading),
        },
      ),
    );
  }
}

class _DocumentsList extends ConsumerWidget {
  const _DocumentsList({
    required this.docs,
    required this.filter,
    required this.query,
    required this.onFilter,
    required this.onQuery,
  });

  final List<DocumentItem> docs;
  final _DocFilter filter;
  final String query;
  final ValueChanged<_DocFilter> onFilter;
  final ValueChanged<String> onQuery;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final now = ref.watch(clockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final alerts = documentAlertCount(docs, today);
    final visibility = switch (filter) {
      _DocFilter.all => null,
      _DocFilter.shared => DocumentVisibility.shared,
      _DocFilter.private => DocumentVisibility.private,
    };
    final visible = filterDocuments(
      docs,
      visibility: visibility,
      query: query,
    );

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: VivSize.maxContentWidth),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            VivSpacing.screenGutter,
            VivSpacing.sm,
            VivSpacing.screenGutter,
            96,
          ),
          children: [
            VivTextField(
              label: l10n.documentsSearchHint,
              prefixIcon: LucideIcons.search,
              onChanged: onQuery,
            ),
            const SizedBox(height: VivSpacing.md),
            VivChoiceChips<_DocFilter>(
              selected: filter,
              onSelected: onFilter,
              options: [
                VivOption(value: _DocFilter.all, label: l10n.documentsFilterAll),
                VivOption(
                  value: _DocFilter.shared,
                  label: l10n.documentsFilterShared,
                  icon: LucideIcons.users,
                ),
                VivOption(
                  value: _DocFilter.private,
                  label: l10n.documentsFilterPrivate,
                  icon: LucideIcons.lock,
                ),
              ],
            ),
            if (alerts > 0) ...[
              const SizedBox(height: VivSpacing.md),
              VivNotice(
                message: l10n.documentsAlertsSummary(alerts),
                tone: VivNoticeTone.warning,
              ),
            ],
            const SizedBox(height: VivSpacing.lg),
            if (visible.isEmpty)
              VivCard(
                child: Text(
                  l10n.documentsEmptyTitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: context.vivColors.textSecondary,
                  ),
                ),
              )
            else
              VivCard(
                padding: const EdgeInsets.symmetric(vertical: VivSpacing.xs),
                child: Column(
                  children: [
                    for (final doc in visible)
                      _DocumentTile(doc: doc, today: today),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DocumentTile extends StatelessWidget {
  const _DocumentTile({required this.doc, required this.today});

  final DocumentItem doc;
  final DateTime today;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final viv = context.vivColors;
    final expiryStatus = documentExpiryStatusOf(doc, today);
    final expiryLabel = l10n.documentExpiryLabel(doc, today);

    return InkWell(
      onTap: () => context.push(AppRoutes.document(doc.id)),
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
                documentCategoryIcon(doc.category),
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            const SizedBox(width: VivSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: VivSpacing.xs,
                children: [
                  Text(doc.title, style: text.bodyLarge),
                  Text(
                    l10n.documentCategory(doc.category),
                    style: text.bodySmall?.copyWith(color: viv.textSecondary),
                  ),
                  Wrap(
                    spacing: VivSpacing.xs,
                    runSpacing: VivSpacing.xs,
                    children: [
                      VivBadge(
                        label: doc.isPrivate
                            ? l10n.documentsFilterPrivate
                            : l10n.documentsFilterShared,
                        tone: doc.isPrivate
                            ? VivBadgeTone.info
                            : VivBadgeTone.neutral,
                      ),
                      if (expiryLabel != null)
                        VivBadge(
                          label: expiryLabel,
                          tone: documentExpiryTone(expiryStatus),
                        ),
                    ],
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
