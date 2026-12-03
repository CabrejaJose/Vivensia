import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/document_item.dart';
import '../../domain/repositories/documents_repository.dart';

/// Documentos en Supabase. RLS limita al hogar y protege los privados.
class SupabaseDocumentsRepository implements DocumentsRepository {
  SupabaseDocumentsRepository(this._client);

  final SupabaseClient _client;

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on DocumentFailure {
      rethrow;
    } on PostgrestException catch (e) {
      throw switch (e.code) {
        '42501' || 'PGRST116' => DocumentFailure.forbidden,
        '23514' ||
        '23503' ||
        '23505' ||
        '22P02' ||
        '22008' => DocumentFailure.invalidInput,
        _ => DocumentFailure.unexpected,
      };
    } on SocketException {
      throw DocumentFailure.network;
    } on TimeoutException {
      throw DocumentFailure.network;
    } catch (_) {
      throw DocumentFailure.unexpected;
    }
  }

  static String? _date(DateTime? d) => d == null
      ? null
      : '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  static DocumentItem _doc(Map<String, dynamic> r) => DocumentItem(
    id: r['id'] as String,
    householdId: r['household_id'] as String,
    ownerId: r['owner_id'] as String,
    title: r['title'] as String,
    visibility:
        DocumentVisibility.values.asNameMap()[r['visibility']] ??
        DocumentVisibility.shared,
    category:
        DocumentCategory.values.asNameMap()[r['category']] ??
        DocumentCategory.other,
    expiresOn: r['expires_on'] == null
        ? null
        : DateTime.parse(r['expires_on'] as String),
    notes: r['notes'] as String?,
    storagePath: r['storage_path'] as String?,
    mimeType: r['mime_type'] as String?,
    sizeBytes: r['size_bytes'] as int?,
  );

  @override
  Future<List<DocumentItem>> fetchDocuments(String householdId) =>
      _guard(() async {
        final rows = await _client
            .from('documents')
            .select()
            .eq('household_id', householdId)
            .order('title');
        return rows.map(_doc).toList();
      });

  @override
  Future<void> saveDocument(DocumentItem d, {required bool isNew}) =>
      _guard(() async {
        final fields = {
          'title': d.title.trim(),
          'visibility': d.visibility.name,
          'category': d.category.name,
          'expires_on': _date(d.expiresOn),
          'notes': d.notes,
          'storage_path': d.storagePath,
          'mime_type': d.mimeType,
          'size_bytes': d.sizeBytes,
        };
        if (isNew) {
          // `owner_id` lo sella el servidor por trigger.
          await _client.from('documents').insert({
            'id': d.id,
            'household_id': d.householdId,
            ...fields,
          });
        } else {
          await _client.from('documents').update(fields).eq('id', d.id);
        }
      });

  @override
  Future<void> deleteDocument(String documentId) => _guard(() async {
    await _client.from('documents').delete().eq('id', documentId);
  });
}
