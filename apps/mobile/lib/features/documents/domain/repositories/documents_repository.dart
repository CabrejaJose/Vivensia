import '../entities/document_item.dart';

enum DocumentFailure implements Exception {
  network,
  forbidden,
  invalidInput,
  unexpected,
}

/// Documentos del hogar (compartidos y privados). Lanzan [DocumentFailure].
abstract interface class DocumentsRepository {
  Future<List<DocumentItem>> fetchDocuments(String householdId);
  Future<void> saveDocument(DocumentItem document, {required bool isNew});
  Future<void> deleteDocument(String documentId);
}
