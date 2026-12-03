import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/key_value_store.dart';
import '../../auth/application/auth_providers.dart';
import '../../auth/domain/auth_status.dart';
import '../data/repositories/in_memory_household_repository.dart';
import '../domain/entities/household.dart';
import '../domain/household_validators.dart';
import '../domain/repositories/household_repository.dart';

/// Por defecto, hogar de demostración en memoria (modo sin backend).
/// Con backend se sobrescribe en `bootstrap()` con Supabase.
final householdRepositoryProvider = Provider<HouseholdRepository>(
  (ref) => InMemoryHouseholdRepository.demo(),
);

/// Hogares del usuario (vacío sin sesión).
final myHouseholdsProvider = FutureProvider<List<Household>>((ref) async {
  final status = await ref.watch(authStatusProvider.future);
  if (status is AuthSignedOut) return const [];
  return ref.watch(householdRepositoryProvider).fetchMyHouseholds();
}, retry: (retryCount, error) => null);

const _activeHouseholdKey = 'vivensia.activeHouseholdId';

/// Id del hogar activo elegido por el usuario (persistido localmente).
class ActiveHouseholdIdController extends AsyncNotifier<String?> {
  @override
  Future<String?> build() =>
      ref.watch(keyValueStoreProvider).getString(_activeHouseholdKey);

  Future<void> select(String? householdId) async {
    final store = ref.read(keyValueStoreProvider);
    if (householdId == null) {
      await store.remove(_activeHouseholdKey);
    } else {
      await store.setString(_activeHouseholdKey, householdId);
    }
    state = AsyncData(householdId);
  }
}

final activeHouseholdIdProvider =
    AsyncNotifierProvider<ActiveHouseholdIdController, String?>(
      ActiveHouseholdIdController.new,
    );

/// Hogar activo: el elegido si sigue existiendo; si no, el primero.
final activeHouseholdProvider = Provider<Household?>((ref) {
  final households = ref.watch(myHouseholdsProvider).value ?? const [];
  if (households.isEmpty) return null;
  final selected = ref.watch(activeHouseholdIdProvider).value;
  return households.firstWhere(
    (h) => h.id == selected,
    orElse: () => households.first,
  );
});

final householdMembersProvider =
    FutureProvider.family<List<HouseholdMember>, String>(
      (ref, householdId) =>
          ref.watch(householdRepositoryProvider).fetchMembers(householdId),
      retry: (retryCount, error) => null,
    );

/// Integrantes del hogar activo (vacío si no hay hogar).
final activeMembersProvider = Provider<List<HouseholdMember>>((ref) {
  final household = ref.watch(activeHouseholdProvider);
  if (household == null) return const [];
  return ref.watch(householdMembersProvider(household.id)).value ?? const [];
});

final householdInvitationsProvider =
    FutureProvider.family<List<HouseholdInvitation>, String>(
      (ref, householdId) =>
          ref.watch(householdRepositoryProvider).fetchInvitations(householdId),
      retry: (retryCount, error) => null,
    );

/// Casos de uso de hogares. Lanzan [HouseholdFailure].
class HouseholdActions {
  HouseholdActions(this._ref);

  final Ref _ref;

  HouseholdRepository get _repo => _ref.read(householdRepositoryProvider);

  Future<void> _activate(String householdId) async {
    _ref.invalidate(myHouseholdsProvider);
    await _ref.read(activeHouseholdIdProvider.notifier).select(householdId);
  }

  Future<Household> create({
    required String name,
    required String currencyCode,
    required String timeZone,
  }) async {
    final household = await _repo.createHousehold(
      name: name.trim(),
      currencyCode: currencyCode.toUpperCase(),
      timeZone: timeZone,
    );
    await _activate(household.id);
    return household;
  }

  Future<void> join(String code) async {
    final householdId = await _repo.acceptInvitation(
      normalizeInvitationCode(code),
    );
    await _activate(householdId);
  }

  Future<void> select(String householdId) =>
      _ref.read(activeHouseholdIdProvider.notifier).select(householdId);

  Future<void> update(
    String householdId, {
    String? name,
    String? currencyCode,
    String? timeZone,
  }) async {
    await _repo.updateHousehold(
      householdId,
      name: name,
      currencyCode: currencyCode,
      timeZone: timeZone,
    );
    _ref.invalidate(myHouseholdsProvider);
  }

  Future<void> _afterLeaving(String householdId) async {
    final active = _ref.read(activeHouseholdIdProvider).value;
    if (active == householdId) {
      await _ref.read(activeHouseholdIdProvider.notifier).select(null);
    }
    _ref.invalidate(myHouseholdsProvider);
  }

  Future<void> delete(String householdId) async {
    await _repo.deleteHousehold(householdId);
    await _afterLeaving(householdId);
  }

  Future<void> leave(String householdId) async {
    await _repo.leaveHousehold(householdId);
    await _afterLeaving(householdId);
  }

  Future<void> changeRole(
    String householdId,
    String userId,
    HouseholdRole role,
  ) async {
    await _repo.updateMemberRole(householdId, userId, role);
    _ref.invalidate(householdMembersProvider(householdId));
    _ref.invalidate(myHouseholdsProvider);
  }

  Future<void> removeMember(String householdId, String userId) async {
    await _repo.removeMember(householdId, userId);
    _ref.invalidate(householdMembersProvider(householdId));
  }

  Future<HouseholdInvitation> invite(
    String householdId, {
    HouseholdRole role = HouseholdRole.member,
  }) async {
    final invitation = await _repo.createInvitation(householdId, role: role);
    _ref.invalidate(householdInvitationsProvider(householdId));
    return invitation;
  }

  Future<void> revokeInvitation(String householdId, String invitationId) async {
    await _repo.revokeInvitation(invitationId);
    _ref.invalidate(householdInvitationsProvider(householdId));
  }
}

final householdActionsProvider = Provider<HouseholdActions>(
  HouseholdActions.new,
);
