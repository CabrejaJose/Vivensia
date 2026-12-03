enum DocumentVisibility { shared, private }

enum DocumentCategory {
  identity,
  home,
  vehicle,
  health,
  finance,
  warranty,
  other,
}

/// Documento del hogar (compartido o privado). Preparado para enlazar un
/// archivo en un bucket privado de Supabase Storage cuando esté configurado.
class DocumentItem {
  const DocumentItem({
    required this.id,
    required this.householdId,
    required this.ownerId,
    required this.title,
    this.visibility = DocumentVisibility.shared,
    this.category = DocumentCategory.other,
    this.expiresOn,
    this.notes,
    this.storagePath,
    this.mimeType,
    this.sizeBytes,
  });

  final String id;
  final String householdId;
  final String ownerId;
  final String title;
  final DocumentVisibility visibility;
  final DocumentCategory category;
  final DateTime? expiresOn;
  final String? notes;
  final String? storagePath;
  final String? mimeType;
  final int? sizeBytes;

  bool get hasAttachment => storagePath != null;
  bool get isPrivate => visibility == DocumentVisibility.private;
}
