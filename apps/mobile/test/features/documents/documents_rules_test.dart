import 'package:flutter_test/flutter_test.dart';
import 'package:vivensia/features/documents/domain/documents_rules.dart';
import 'package:vivensia/features/documents/domain/entities/document_item.dart';

void main() {
  final today = DateTime(2026, 11, 24);

  DocumentItem doc({
    String id = 'd1',
    String title = 'Contrato',
    DocumentVisibility visibility = DocumentVisibility.shared,
    DateTime? expiresOn,
    String? notes,
  }) => DocumentItem(
    id: id,
    householdId: 'h1',
    ownerId: 'u1',
    title: title,
    visibility: visibility,
    expiresOn: expiresOn,
    notes: notes,
  );

  group('documentExpiryStatusOf', () {
    test('clasifica sin fecha, vigente, por caducar y caducado', () {
      expect(documentExpiryStatusOf(doc(), today), DocumentExpiryStatus.none);
      expect(
        documentExpiryStatusOf(doc(expiresOn: DateTime(2026, 11, 20)), today),
        DocumentExpiryStatus.expired,
      );
      expect(
        documentExpiryStatusOf(doc(expiresOn: DateTime(2026, 12, 10)), today),
        DocumentExpiryStatus.expiringSoon,
      );
      expect(
        documentExpiryStatusOf(doc(expiresOn: DateTime(2027, 6, 1)), today),
        DocumentExpiryStatus.valid,
      );
    });
  });

  group('filterDocuments y documentAlertCount', () {
    test('filtra por visibilidad y búsqueda en título/notas', () {
      final list = [
        doc(
          id: '1',
          title: 'Seguro coche',
          visibility: DocumentVisibility.shared,
          expiresOn: DateTime(2026, 12, 5),
        ),
        doc(
          id: '2',
          title: 'Pasaporte',
          visibility: DocumentVisibility.private,
          notes: 'Renovar en consulado',
        ),
        doc(
          id: '3',
          title: 'Garantía',
          visibility: DocumentVisibility.shared,
          expiresOn: DateTime(2026, 11, 1),
        ),
      ];
      expect(documentAlertCount(list, today), 2);
      expect(
        filterDocuments(list, visibility: DocumentVisibility.private).single.id,
        '2',
      );
      expect(filterDocuments(list, query: 'consulado').single.id, '2');
    });
  });

  group('isValidAttachment y formatBytes', () {
    test('valida ruta prefijada, MIME, traversal y tamaño máximo', () {
      expect(
        isValidAttachment(
          householdId: 'h1',
          documentId: 'd1',
          storagePath: null,
          mimeType: null,
          sizeBytes: null,
        ),
        isTrue,
      );
      expect(
        isValidAttachment(
          householdId: 'h1',
          documentId: 'd1',
          storagePath: 'h1/d1/contrato.pdf',
          mimeType: 'application/pdf',
          sizeBytes: 1024,
        ),
        isTrue,
      );
      expect(
        isValidAttachment(
          householdId: 'h1',
          documentId: 'd1',
          storagePath: 'h1/d1/../otro.pdf',
          mimeType: 'application/pdf',
          sizeBytes: 1024,
        ),
        isFalse,
      );
      expect(
        isValidAttachment(
          householdId: 'h1',
          documentId: 'd1',
          storagePath: 'h1/d1/a.exe',
          mimeType: 'application/x-msdownload',
          sizeBytes: 1024,
        ),
        isFalse,
      );
      expect(
        isValidAttachment(
          householdId: 'h1',
          documentId: 'd1',
          storagePath: 'h1/d1/big.pdf',
          mimeType: 'application/pdf',
          sizeBytes: maxDocumentBytes + 1,
        ),
        isFalse,
      );
    });

    test('formatea bytes en B, KB y MB', () {
      expect(formatBytes(512), '512 B');
      expect(formatBytes(2048), '2 KB');
      expect(formatBytes(1572864), '1.5 MB');
    });
  });
}
