import 'dart:async';
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../domain/entities/household.dart';
import '../../domain/repositories/household_repository.dart';

/// Hogares en Supabase. RLS y las funciones `create_household`,
/// `create_household_invitation` y `accept_household_invitation` aplican los
/// permisos; aquí solo se traducen errores.
class SupabaseHouseholdRepository implements HouseholdRepository {
  SupabaseHouseholdRepository(this._client);

  final SupabaseClient _client;

  @override
  String? get currentUserId => _client.auth.currentUser?.id;

  String get _uid {
    final id = currentUserId;
    if (id == null) throw HouseholdFailure.forbidden;
    return id;
  }

  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on HouseholdFailure {
      rethrow;
    } on PostgrestException catch (e) {
      throw _map(e);
    } on SocketException {
      throw HouseholdFailure.network;
    } on TimeoutException {
      throw HouseholdFailure.network;
    } catch (_) {
      throw HouseholdFailure.unexpected;
    }
  }

  static HouseholdFailure _map(PostgrestException e) {
    switch (e.message) {
      case 'last_owner':
        return HouseholdFailure.lastOwner;
      case 'invalid_invitation':
        return HouseholdFailure.invalidCode;
      case 'invitation_expired':
        return HouseholdFailure.expiredCode;
      case 'already_member':
        return HouseholdFailure.alreadyMember;
      case 'household_limit_reached':
      case 'invitation_limit_reached':
        return HouseholdFailure.limitReached;
    }
    return switch (e.code) {
      '42501' || '28000' => HouseholdFailure.forbidden,
      '23514' || '22023' || '22P02' => HouseholdFailure.invalidInput,
      'PGRST116' => HouseholdFailure.notFound,
      _ => HouseholdFailure.unexpected,
    };
  }

  static Household _household(Map<String, dynamic> row, HouseholdRole role) =>
      Household(
        id: row['id'] as String,
        name: row['name'] as String,
        currencyCode: (row['currency_code'] as String).trim(),
        timeZone: row['time_zone'] as String,
        myRole: role,
      );

  static HouseholdInvitation _invitation(Map<String, dynamic> row) =>
      HouseholdInvitation(
        id: row['id'] as String,
        code: row['code'] as String,
        role: HouseholdRole.parse(row['role'] as String?),
        expiresAt: DateTime.parse(row['expires_at'] as String),
      );

  /// Exige que la operación haya afectado alguna fila (si RLS la filtró,
  /// no hay permiso).
  static void _requireRows(List<dynamic> rows) {
    if (rows.isEmpty) throw HouseholdFailure.forbidden;
  }

  @override
  Future<List<Household>> fetchMyHouseholds() => _guard(() async {
    final rows = await _client
        .from('household_members')
        .select('role, households(id, name, currency_code, time_zone)')
        .eq('user_id', _uid);
    final households = [
      for (final row in rows)
        if (row['households'] != null)
          _household(
            row['households'] as Map<String, dynamic>,
            HouseholdRole.parse(row['role'] as String?),
          ),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return households;
  });

  @override
  Future<Household> createHousehold({
    required String name,
    required String currencyCode,
    required String timeZone,
  }) => _guard(() async {
    final row = await _client.rpc<Map<String, dynamic>>(
      'create_household',
      params: {
        'p_name': name,
        'p_currency_code': currencyCode,
        'p_time_zone': timeZone,
      },
    );
    return _household(row, HouseholdRole.owner);
  });

  @override
  Future<Household> updateHousehold(
    String householdId, {
    String? name,
    String? currencyCode,
    String? timeZone,
  }) => _guard(() async {
    final changes = <String, Object>{
      'name': ?name?.trim(),
      'currency_code': ?currencyCode?.toUpperCase(),
      'time_zone': ?timeZone,
    };
    final rows = await _client
        .from('households')
        .update(changes)
        .eq('id', householdId)
        .select('id, name, currency_code, time_zone');
    _requireRows(rows);
    final role = await _client
        .from('household_members')
        .select('role')
        .eq('household_id', householdId)
        .eq('user_id', _uid)
        .single();
    return _household(rows.first, HouseholdRole.parse(role['role'] as String?));
  });

  @override
  Future<void> deleteHousehold(String householdId) => _guard(() async {
    _requireRows(
      await _client
          .from('households')
          .delete()
          .eq('id', householdId)
          .select('id'),
    );
  });

  @override
  Future<List<HouseholdMember>> fetchMembers(String householdId) =>
      _guard(() async {
        final rows = await _client
            .from('household_members')
            .select('user_id, role, joined_at, profiles(display_name)')
            .eq('household_id', householdId)
            .order('joined_at', ascending: true);
        return [
          for (final row in rows)
            HouseholdMember(
              userId: row['user_id'] as String,
              role: HouseholdRole.parse(row['role'] as String?),
              joinedAt: DateTime.parse(row['joined_at'] as String),
              displayName:
                  (row['profiles'] as Map<String, dynamic>?)?['display_name']
                      as String?,
            ),
        ];
      });

  @override
  Future<void> updateMemberRole(
    String householdId,
    String userId,
    HouseholdRole role,
  ) => _guard(() async {
    _requireRows(
      await _client
          .from('household_members')
          .update({'role': role.name})
          .eq('household_id', householdId)
          .eq('user_id', userId)
          .select('user_id'),
    );
  });

  @override
  Future<void> removeMember(String householdId, String userId) =>
      _guard(() async {
        _requireRows(
          await _client
              .from('household_members')
              .delete()
              .eq('household_id', householdId)
              .eq('user_id', userId)
              .select('user_id'),
        );
      });

  @override
  Future<void> leaveHousehold(String householdId) =>
      removeMember(householdId, _uid);

  @override
  Future<HouseholdInvitation> createInvitation(
    String householdId, {
    HouseholdRole role = HouseholdRole.member,
  }) => _guard(() async {
    final row = await _client.rpc<Map<String, dynamic>>(
      'create_household_invitation',
      params: {'p_household_id': householdId, 'p_role': role.name},
    );
    return _invitation(row);
  });

  @override
  Future<List<HouseholdInvitation>> fetchInvitations(String householdId) =>
      _guard(() async {
        final rows = await _client
            .from('household_invitations')
            .select('id, code, role, expires_at')
            .eq('household_id', householdId)
            .isFilter('accepted_at', null)
            .gt('expires_at', DateTime.now().toUtc().toIso8601String())
            .order('created_at', ascending: true);
        return rows.map(_invitation).toList();
      });

  @override
  Future<void> revokeInvitation(String invitationId) => _guard(() async {
    _requireRows(
      await _client
          .from('household_invitations')
          .delete()
          .eq('id', invitationId)
          .select('id'),
    );
  });

  @override
  Future<String> acceptInvitation(String code) => _guard(() async {
    final id = await _client.rpc<String>(
      'accept_household_invitation',
      params: {'p_code': code},
    );
    return id;
  });
}
