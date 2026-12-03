import 'package:intl/intl.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';

import '../../../design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/documents_rules.dart';
import '../domain/entities/document_item.dart';

IconData documentCategoryIcon(DocumentCategory c) => switch (c) {
  DocumentCategory.identity => LucideIcons.idCard,
  DocumentCategory.home => LucideIcons.house,
  DocumentCategory.vehicle => LucideIcons.car,
  DocumentCategory.health => LucideIcons.heartPulse,
  DocumentCategory.finance => LucideIcons.wallet,
  DocumentCategory.warranty => LucideIcons.shieldCheck,
  DocumentCategory.other => LucideIcons.fileText,
};

VivBadgeTone documentExpiryTone(DocumentExpiryStatus s) => switch (s) {
  DocumentExpiryStatus.expired => VivBadgeTone.danger,
  DocumentExpiryStatus.expiringSoon => VivBadgeTone.warning,
  DocumentExpiryStatus.valid => VivBadgeTone.success,
  DocumentExpiryStatus.none => VivBadgeTone.neutral,
};

extension DocumentsMessages on AppLocalizations {
  String documentCategory(DocumentCategory c) => switch (c) {
    DocumentCategory.identity => docCatIdentity,
    DocumentCategory.home => docCatHome,
    DocumentCategory.vehicle => docCatVehicle,
    DocumentCategory.health => docCatHealth,
    DocumentCategory.finance => docCatFinance,
    DocumentCategory.warranty => docCatWarranty,
    DocumentCategory.other => docCatOther,
  };

  String documentVisibility(DocumentVisibility v) => switch (v) {
    DocumentVisibility.shared => documentVisibilityShared,
    DocumentVisibility.private => documentVisibilityPrivate,
  };

  String documentDate(DateTime d) {
    final s = DateFormat.yMMMd(localeName).format(d);
    return s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
  }

  String? documentExpiryLabel(DocumentItem doc, DateTime today) {
    final status = documentExpiryStatusOf(doc, today);
    final days = daysUntilDocumentExpiry(doc, today);
    return switch (status) {
      DocumentExpiryStatus.none => null,
      DocumentExpiryStatus.expired => documentExpired,
      DocumentExpiryStatus.expiringSoon => documentExpiringInDays(days ?? 0),
      DocumentExpiryStatus.valid => documentValidUntil(
        documentDate(doc.expiresOn!),
      ),
    };
  }
}

void showDocumentsError(BuildContext context) {
  final l10n = AppLocalizations.of(context);
  ScaffoldMessenger.of(
    context,
  ).showSnackBar(SnackBar(content: Text(l10n.documentsError)));
}
