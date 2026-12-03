import 'entities/document_item.dart';

/// Días de antelación para avisar de que un documento va a caducar.
const documentExpirySoonDays = 30;

/// Límite de tamaño de archivo (20 MB), alineado con la BD.
const maxDocumentBytes = 20 * 1024 * 1024;

/// Tipos MIME admitidos, alineados con la BD.
const allowedDocumentMimeTypes = {
  'application/pdf',
  'image/jpeg',
  'image/png',
  'image/webp',
  'text/plain',
};

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);

enum DocumentExpiryStatus { none, valid, expiringSoon, expired }

DocumentExpiryStatus documentExpiryStatusOf(
  DocumentItem doc,
  DateTime today,
) {
  final until = doc.expiresOn;
  if (until == null) return DocumentExpiryStatus.none;
  final days = _day(until).difference(_day(today)).inDays;
  if (days < 0) return DocumentExpiryStatus.expired;
  if (days <= documentExpirySoonDays) return DocumentExpiryStatus.expiringSoon;
  return DocumentExpiryStatus.valid;
}

/// Días hasta la caducidad (negativo si ya caducó).
int? daysUntilDocumentExpiry(DocumentItem doc, DateTime today) =>
    doc.expiresOn == null
    ? null
    : _day(doc.expiresOn!).difference(_day(today)).inDays;

/// Documentos caducados o por caducar pronto.
int documentAlertCount(Iterable<DocumentItem> docs, DateTime today) => docs
    .where((d) {
      final s = documentExpiryStatusOf(d, today);
      return s == DocumentExpiryStatus.expired ||
          s == DocumentExpiryStatus.expiringSoon;
    })
    .length;

/// Filtra por visibilidad (opcional) y texto en título/notas.
List<DocumentItem> filterDocuments(
  Iterable<DocumentItem> docs, {
  DocumentVisibility? visibility,
  String query = '',
}) {
  final q = query.trim().toLowerCase();
  return [
    for (final d in docs)
      if ((visibility == null || d.visibility == visibility) &&
          (q.isEmpty ||
              d.title.toLowerCase().contains(q) ||
              (d.notes?.toLowerCase().contains(q) ?? false)))
        d,
  ];
}

/// Formatea un tamaño en bytes de forma legible ("240 KB", "1,5 MB").
String formatBytes(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
  final mb = bytes / (1024 * 1024);
  return '${mb.toStringAsFixed(1)} MB';
}

/// Comprueba que los metadatos de un adjunto cumplan el modelo de amenazas.
bool isValidAttachment({
  required String householdId,
  required String documentId,
  required String? storagePath,
  required String? mimeType,
  required int? sizeBytes,
}) {
  if (storagePath == null && mimeType == null && sizeBytes == null) {
    return true;
  }
  if (storagePath == null || mimeType == null || sizeBytes == null) {
    return false;
  }
  if (storagePath.length > 255 ||
      storagePath.contains('..') ||
      !storagePath.startsWith('$householdId/$documentId/')) {
    return false;
  }
  if (!allowedDocumentMimeTypes.contains(mimeType)) return false;
  return sizeBytes >= 1 && sizeBytes <= maxDocumentBytes;
}
