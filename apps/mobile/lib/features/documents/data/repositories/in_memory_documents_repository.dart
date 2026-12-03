import '../../domain/documents_rules.dart';
import '../../domain/entities/document_item.dart';
import '../../domain/repositories/documents_repository.dart';

/// Documentos en memoria: modo demostración y pruebas.
class InMemoryDocumentsRepository implements DocumentsRepository {
  InMemoryDocumentsRepository();

  factory InMemoryDocumentsRepository.demo({DateTime Function()? clock}) {
    final repo = InMemoryDocumentsRepository();
    final now = (clock ?? DateTime.now)();
    final today = DateTime(now.year, now.month, now.day);
    DateTime day(int d) => DateTime(today.year, today.month, today.day + d);
    const h = 'demo-household';
    const me = 'demo-user';

    repo._docs['demo-d-lease'] = DocumentItem(
      id: 'demo-d-lease',
      householdId: h,
      ownerId: me,
      title: 'Contrato de alquiler',
      visibility: DocumentVisibility.shared,
      category: DocumentCategory.home,
      expiresOn: day(180),
      notes: 'Renovación anual con preaviso de 30 días.',
      storagePath: '$h/demo-d-lease/contrato.pdf',
      mimeType: 'application/pdf',
      sizeBytes: 312000,
    );
    repo._docs['demo-d-insurance'] = DocumentItem(
      id: 'demo-d-insurance',
      householdId: h,
      ownerId: me,
      title: 'Póliza del seguro del coche',
      visibility: DocumentVisibility.shared,
      category: DocumentCategory.vehicle,
      expiresOn: day(18),
      notes: 'Asistencia 24h incluida.',
    );
    repo._docs['demo-d-passport'] = DocumentItem(
      id: 'demo-d-passport',
      householdId: h,
      ownerId: me,
      title: 'Pasaporte',
      visibility: DocumentVisibility.private,
      category: DocumentCategory.identity,
      expiresOn: day(420),
      notes: 'Solo visible para ti.',
    );
    repo._docs['demo-d-warranty'] = DocumentItem(
      id: 'demo-d-warranty',
      householdId: h,
      ownerId: me,
      title: 'Factura de la lavadora',
      visibility: DocumentVisibility.shared,
      category: DocumentCategory.warranty,
      expiresOn: day(-5),
    );
    return repo;
  }

  final Map<String, DocumentItem> _docs = {};

  DocumentFailure? nextFailure;

  void _check() {
    final f = nextFailure;
    if (f != null) {
      nextFailure = null;
      throw f;
    }
  }

  @override
  Future<List<DocumentItem>> fetchDocuments(String householdId) async {
    _check();
    return _docs.values.where((d) => d.householdId == householdId).toList()
      ..sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
  }

  @override
  Future<void> saveDocument(DocumentItem doc, {required bool isNew}) async {
    _check();
    final title = doc.title.trim();
    if (title.isEmpty ||
        title.length > 120 ||
        !isValidAttachment(
          householdId: doc.householdId,
          documentId: doc.id,
          storagePath: doc.storagePath,
          mimeType: doc.mimeType,
          sizeBytes: doc.sizeBytes,
        )) {
      throw DocumentFailure.invalidInput;
    }
    if (isNew == _docs.containsKey(doc.id)) {
      throw isNew ? DocumentFailure.invalidInput : DocumentFailure.forbidden;
    }
    _docs[doc.id] = DocumentItem(
      id: doc.id,
      householdId: doc.householdId,
      ownerId: isNew ? doc.ownerId : _docs[doc.id]!.ownerId,
      title: title,
      visibility: doc.visibility,
      category: doc.category,
      expiresOn: doc.expiresOn,
      notes: doc.notes,
      storagePath: doc.storagePath,
      mimeType: doc.mimeType,
      sizeBytes: doc.sizeBytes,
    );
  }

  @override
  Future<void> deleteDocument(String documentId) async {
    _check();
    _docs.remove(documentId);
  }
}
