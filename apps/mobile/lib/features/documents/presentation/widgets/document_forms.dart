import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/utils/clock.dart';
import '../../../../design_system/design_system.dart';
import '../../../../l10n/app_localizations.dart';
import '../../application/documents_providers.dart';
import '../../domain/entities/document_item.dart';
import '../../domain/repositories/documents_repository.dart';
import '../documents_messages.dart';

/// Crear o editar un documento del hogar (compartido o privado).
Future<String?> showDocumentForm(
  BuildContext context,
  WidgetRef ref, {
  DocumentItem? document,
}) {
  final l10n = AppLocalizations.of(context);
  final formKey = GlobalKey<FormState>();
  final title = TextEditingController(text: document?.title);
  final notes = TextEditingController(text: document?.notes);
  var visibility = document?.visibility ?? DocumentVisibility.shared;
  var category = document?.category ?? DocumentCategory.home;
  var expiresOn = document?.expiresOn;

  return showVivBottomSheet<String>(
    context,
    title: document == null ? l10n.addDocument : l10n.editDocument,
    builder: (sheet) => StatefulBuilder(
      builder: (context, setState) => SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: VivSpacing.lg,
            children: [
              VivTextField(
                label: l10n.documentTitleLabel,
                controller: title,
                prefixIcon: LucideIcons.fileText,
                validator: (v) =>
                    (v ?? '').trim().isEmpty ? l10n.errorNameRequired2 : null,
              ),
              VivSectionHeader(title: l10n.documentVisibilityLabel),
              VivChoiceChips<DocumentVisibility>(
                selected: visibility,
                onSelected: (v) => setState(() => visibility = v),
                options: [
                  VivOption(
                    value: DocumentVisibility.shared,
                    label: l10n.documentVisibilityShared,
                    icon: LucideIcons.users,
                  ),
                  VivOption(
                    value: DocumentVisibility.private,
                    label: l10n.documentVisibilityPrivate,
                    icon: LucideIcons.lock,
                  ),
                ],
              ),
              if (visibility == DocumentVisibility.private)
                VivNotice(
                  message: l10n.documentPrivateHint,
                  tone: VivNoticeTone.info,
                ),
              VivSectionHeader(title: l10n.documentCategoryLabel),
              VivChoiceChips<DocumentCategory>(
                selected: category,
                onSelected: (v) => setState(() => category = v),
                options: [
                  for (final c in DocumentCategory.values)
                    VivOption(
                      value: c,
                      label: l10n.documentCategory(c),
                      icon: documentCategoryIcon(c),
                    ),
                ],
              ),
              VivListTile(
                icon: LucideIcons.calendarDays,
                title: l10n.documentExpiresLabel,
                subtitle: expiresOn == null
                    ? l10n.noExpiry
                    : l10n.documentDate(expiresOn!),
                showChevron: true,
                onTap: () async {
                  final now = ref.read(clockProvider)();
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: expiresOn ?? now,
                    firstDate: DateTime(1990),
                    lastDate: DateTime(2100),
                  );
                  if (picked != null) setState(() => expiresOn = picked);
                },
              ),
              if (expiresOn != null)
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: TextButton(
                    onPressed: () => setState(() => expiresOn = null),
                    child: Text(l10n.clearDate),
                  ),
                ),
              VivTextField(
                label: l10n.documentNotesLabel,
                controller: notes,
                maxLines: 3,
              ),
              VivButton(
                label: l10n.save,
                expand: true,
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;
                  final navigator = Navigator.of(sheet);
                  try {
                    final id = await ref
                        .read(documentsActionsProvider)
                        .saveDocument(
                          existing: document,
                          title: title.text,
                          visibility: visibility,
                          category: category,
                          expiresOn: expiresOn,
                          notes: notes.text,
                        );
                    navigator.pop(id);
                  } on DocumentFailure {
                    navigator.pop();
                    if (context.mounted) showDocumentsError(context);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
