import '../../domain/entities/household.dart';
import '../../domain/household_validators.dart';
import '../../domain/repositories/household_repository.dart';

/// Hogares en memoria: modo demostración (sin backend) y pruebas.
/// Replica las reglas de negocio del servidor (roles, último owner,
/// invitaciones de un solo uso).
class InMemoryHouseholdRepository implements HouseholdRepository {
  InMemoryHouseholdRepository({
    this.userId = 'demo-user',
    List<Household> households = const [],
    Map<String, List<HouseholdMember>> members = const {},
  }) {
    for (final h in households) {
      _households[h.id] = h;
      _members[h.id] = [...?members[h.id]];
    }
  }

  /// Hogar de ejemplo con tres integrantes ficticios.
  factory InMemoryHouseholdRepository.demo({String userId = 'demo-user'}) {
    const id = 'demo-household';
    final since = DateTime(2026, 1, 10);
    return InMemoryHouseholdRepository(
      userId: userId,
      households: const [
        Household(
          id: id,
          name: '',
          currencyCode: 'DOP',
          timeZone: 'America/Santo_Domingo',
          myRole: HouseholdRole.owner,
          isDemo: true,
        ),
      ],
      members: {
        id: [
          HouseholdMember(
            userId: userId,
            role: HouseholdRole.owner,
            joinedAt: since,
          ),
          HouseholdMember(
            userId: 'demo-luis',
            displayName: 'Luis',
            role: HouseholdRole.admin,
            joinedAt: since.add(const Duration(days: 1)),
          ),
          HouseholdMember(
            userId: 'demo-sofia',
            displayName: 'Sofía',
            role: HouseholdRole.member,
            joinedAt: since.add(const Duration(days: 2)),
          ),
        ],
      },
    );
  }

  final String userId;
  final Map<String, Household> _households = {};
  final Map<String, List<HouseholdMember>> _members = {};
  final Map<String, (String householdId, HouseholdInvitation inv)>
  _invitations = {};
  int _seq = 0;

  /// Si se define, la próxima operación lanza este fallo (pruebas).
  HouseholdFailure? nextFailure;

  /// Invitaciones canjeables por código desde "otro" hogar (pruebas/demo).
  final Map<String, String> externalCodes = {};

  @override
  String? get currentUserId => userId;

  void _check() {
    final f = nextFailure;
    if (f != null) {
      nextFailure = null;
      throw f;
    }
  }

  HouseholdRole? _roleIn(String householdId) {
    for (final m in _members[householdId] ?? const <HouseholdMember>[]) {
      if (m.userId == userId) return m.role;
    }
    return null;
  }

  Household _withMyRole(Household h) => Household(
    id: h.id,
    name: h.name,
    currencyCode: h.currencyCode,
    timeZone: h.timeZone,
    myRole: _roleIn(h.id) ?? HouseholdRole.member,
    isDemo: h.isDemo,
  );

  void _requireRole(String householdId, Set<HouseholdRole> allowed) {
    final role = _roleIn(householdId);
    if (role == null || !allowed.contains(role)) {
      throw HouseholdFailure.forbidden;
    }
  }

  @override
  Future<List<Household>> fetchMyHouseholds() async {
    _check();
    return [
      for (final h in _households.values)
        if (_roleIn(h.id) != null) _withMyRole(h),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  @override
  Future<Household> createHousehold({
    required String name,
    required String currencyCode,
    required String timeZone,
  }) async {
    _check();
    if (validateHouseholdName(name) != null ||
        !RegExp(r'^[A-Z]{3}$').hasMatch(currencyCode.toUpperCase())) {
      throw HouseholdFailure.invalidInput;
    }
    final id = 'household-${++_seq}';
    _households[id] = Household(
      id: id,
      name: name.trim(),
      currencyCode: currencyCode.toUpperCase(),
      timeZone: timeZone,
      myRole: HouseholdRole.owner,
    );
    _members[id] = [
      HouseholdMember(
        userId: userId,
        role: HouseholdRole.owner,
        joinedAt: DateTime.now(),
      ),
    ];
    return _withMyRole(_households[id]!);
  }

  @override
  Future<Household> updateHousehold(
    String householdId, {
    String? name,
    String? currencyCode,
    String? timeZone,
  }) async {
    _check();
    _requireRole(householdId, {HouseholdRole.owner, HouseholdRole.admin});
    if (name != null && validateHouseholdName(name) != null) {
      throw HouseholdFailure.invalidInput;
    }
    final updated = _households[householdId]!.copyWith(
      name: name?.trim(),
      currencyCode: currencyCode?.toUpperCase(),
      timeZone: timeZone,
    );
    _households[householdId] = updated;
    return _withMyRole(updated);
  }

  @override
  Future<void> deleteHousehold(String householdId) async {
    _check();
    _requireRole(householdId, {HouseholdRole.owner});
    _households.remove(householdId);
    _members.remove(householdId);
    _invitations.removeWhere((_, v) => v.$1 == householdId);
  }

  @override
  Future<List<HouseholdMember>> fetchMembers(String householdId) async {
    _check();
    if (_roleIn(householdId) == null) return const [];
    return [...?_members[householdId]];
  }

  void _ensureOwnerRemains(String householdId, String leavingUserId) {
    final owners = _members[householdId]!.where(
      (m) => m.role == HouseholdRole.owner && m.userId != leavingUserId,
    );
    if (owners.isEmpty) throw HouseholdFailure.lastOwner;
  }

  @override
  Future<void> updateMemberRole(
    String householdId,
    String userId,
    HouseholdRole role,
  ) async {
    _check();
    _requireRole(householdId, {HouseholdRole.owner});
    final list = _members[householdId]!;
    final i = list.indexWhere((m) => m.userId == userId);
    if (i < 0) throw HouseholdFailure.notFound;
    if (list[i].role == HouseholdRole.owner && role != HouseholdRole.owner) {
      _ensureOwnerRemains(householdId, userId);
    }
    list[i] = HouseholdMember(
      userId: list[i].userId,
      displayName: list[i].displayName,
      role: role,
      joinedAt: list[i].joinedAt,
    );
  }

  @override
  Future<void> removeMember(String householdId, String targetUserId) async {
    _check();
    final myRole = _roleIn(householdId);
    final list = _members[householdId] ?? [];
    final target = list.where((m) => m.userId == targetUserId).firstOrNull;
    if (myRole == null || target == null) throw HouseholdFailure.forbidden;
    final allowed =
        targetUserId == userId ||
        myRole == HouseholdRole.owner ||
        (myRole == HouseholdRole.admin && target.role == HouseholdRole.member);
    if (!allowed) throw HouseholdFailure.forbidden;
    if (target.role == HouseholdRole.owner) {
      _ensureOwnerRemains(householdId, targetUserId);
    }
    list.removeWhere((m) => m.userId == targetUserId);
  }

  @override
  Future<void> leaveHousehold(String householdId) =>
      removeMember(householdId, userId);

  static const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';

  @override
  Future<HouseholdInvitation> createInvitation(
    String householdId, {
    HouseholdRole role = HouseholdRole.member,
  }) async {
    _check();
    final myRole = _roleIn(householdId);
    if (myRole == null ||
        !myRole.canManage ||
        role == HouseholdRole.owner ||
        (myRole == HouseholdRole.admin && role == HouseholdRole.admin)) {
      throw HouseholdFailure.forbidden;
    }
    final n = ++_seq;
    final code = List.generate(
      8,
      (i) => _alphabet[(n * 7 + i * 13) % _alphabet.length],
    ).join();
    final inv = HouseholdInvitation(
      id: 'invitation-$n',
      code: code,
      role: role,
      expiresAt: DateTime.now().add(const Duration(days: 7)),
    );
    _invitations[inv.id] = (householdId, inv);
    return inv;
  }

  @override
  Future<List<HouseholdInvitation>> fetchInvitations(String householdId) async {
    _check();
    final role = _roleIn(householdId);
    if (role == null || !role.canManage) return const [];
    return [
      for (final (h, inv) in _invitations.values)
        if (h == householdId) inv,
    ];
  }

  @override
  Future<void> revokeInvitation(String invitationId) async {
    _check();
    final entry = _invitations[invitationId];
    if (entry == null) throw HouseholdFailure.forbidden;
    _requireRole(entry.$1, {HouseholdRole.owner, HouseholdRole.admin});
    _invitations.remove(invitationId);
  }

  @override
  Future<String> acceptInvitation(String code) async {
    _check();
    final normalized = normalizeInvitationCode(code);
    final external = externalCodes.remove(normalized);
    if (external != null) {
      if (_roleIn(external) != null) throw HouseholdFailure.alreadyMember;
      _members
          .putIfAbsent(external, () => [])
          .add(
            HouseholdMember(
              userId: userId,
              role: HouseholdRole.member,
              joinedAt: DateTime.now(),
            ),
          );
      return external;
    }
    final match = _invitations.entries
        .where((e) => e.value.$2.code == normalized)
        .firstOrNull;
    if (match == null) throw HouseholdFailure.invalidCode;
    final (householdId, inv) = match.value;
    if (inv.expiresAt.isBefore(DateTime.now())) {
      throw HouseholdFailure.expiredCode;
    }
    if (_roleIn(householdId) != null) throw HouseholdFailure.alreadyMember;
    _invitations.remove(match.key);
    _members[householdId]!.add(
      HouseholdMember(userId: userId, role: inv.role, joinedAt: DateTime.now()),
    );
    return householdId;
  }

  /// Añade un hogar ajeno (pruebas): permite simular unirse por código.
  void addExternalHousehold(Household household, String code) {
    _households[household.id] = household;
    _members.putIfAbsent(household.id, () => []);
    externalCodes[normalizeInvitationCode(code)] = household.id;
  }
}
