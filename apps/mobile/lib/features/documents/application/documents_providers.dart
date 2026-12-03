import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/clock.dart';
import '../../../core/utils/ids.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/domain/auth_status.dart';
import '../../households/application/household_providers.dart';
import '../data/repositories/in_memory_documents_repository.dart';
import '../domain/documents_rules.dart';
import '../domain/entities/document_item.dart';
import '../domain/repositories/documents_repository.dart';

final documentsRepositoryProvider = Provider<DocumentsRepository>(
  (ref) => InMemoryDocumentsRepository.demo(clock: ref.read(clockProvider)),
);

DateTime _today(Ref ref) {
  final n = ref.read(clockProvider)();
  return DateTime(n.year, n.month, n.day);
}

final documentsProvider = FutureProvider<List<DocumentItem>>((ref) async {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return const [];
  return ref.watch(documentsRepositoryProvider).fetchDocuments(household.id);
}, retry: (retryCount, error) => null);

/// Documentos caducados o por caducar (≤ 30 días).
final documentsAlertCountProvider = Provider<int?>((ref) {
  final docs = ref.watch(documentsProvider).value;
  if (docs == null) return null;
  return documentAlertCount(docs, _today(ref));
});

/// Casos de uso de documentos. Lanzan [DocumentFailure].
class DocumentsActions {
  DocumentsActions(this._ref);

  final Ref _ref;

  DocumentsRepository get _repo => _ref.read(documentsRepositoryProvider);

  String get _householdId {
    final h = _ref.read(activeHouseholdProvider);
    if (h == null) throw DocumentFailure.forbidden;
    return h.id;
  }

  String get _currentUserId {
    final status = _ref.read(authStatusProvider).value;
    return switch (status) {
      AuthSignedIn(:final user) => user.id,
      _ => 'demo-user',
    };
  }

  String? _clean(String? s) {
    final t = s?.trim();
    return (t == null || t.isEmpty) ? null : t;
  }

  Future<String> saveDocument({
    DocumentItem? existing,
    required String title,
    required DocumentVisibility visibility,
    required DocumentCategory category,
    DateTime? expiresOn,
    String? notes,
  }) async {
    final doc = DocumentItem(
      id: existing?.id ?? newUuid(),
      householdId: existing?.householdId ?? _householdId,
      ownerId: existing?.ownerId ?? _currentUserId,
      title: title.trim(),
      visibility: visibility,
      category: category,
      expiresOn: expiresOn == null
          ? null
          : DateTime(expiresOn.year, expiresOn.month, expiresOn.day),
      notes: _clean(notes),
      storagePath: existing?.storagePath,
      mimeType: existing?.mimeType,
      sizeBytes: existing?.sizeBytes,
    );
    await _repo.saveDocument(doc, isNew: existing == null);
    _ref.invalidate(documentsProvider);
    return doc.id;
  }

  Future<void> deleteDocument(String documentId) async {
    await _repo.deleteDocument(documentId);
    _ref.invalidate(documentsProvider);
  }
}

final documentsActionsProvider = Provider<DocumentsActions>(
  DocumentsActions.new,
);
