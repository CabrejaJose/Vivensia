import '../entities/household.dart';

enum HouseholdFailure implements Exception {
  network,
  forbidden,
  notFound,
  lastOwner,
  invalidCode,
  expiredCode,
  alreadyMember,
  limitReached,
  invalidInput,
  unexpected,
}

/// Hogares del usuario. Los métodos lanzan [HouseholdFailure].
abstract interface class HouseholdRepository {
  Future<List<Household>> fetchMyHouseholds();

  Future<Household> createHousehold({
    required String name,
    required String currencyCode,
    required String timeZone,
  });

  Future<Household> updateHousehold(
    String householdId, {
    String? name,
    String? currencyCode,
    String? timeZone,
  });

  Future<void> deleteHousehold(String householdId);

  Future<List<HouseholdMember>> fetchMembers(String householdId);

  Future<void> updateMemberRole(
    String householdId,
    String userId,
    HouseholdRole role,
  );

  Future<void> removeMember(String householdId, String userId);

  Future<void> leaveHousehold(String householdId);

  Future<HouseholdInvitation> createInvitation(
    String householdId, {
    HouseholdRole role = HouseholdRole.member,
  });

  Future<List<HouseholdInvitation>> fetchInvitations(String householdId);

  Future<void> revokeInvitation(String invitationId);

  /// Devuelve el id del hogar al que se unió.
  Future<String> acceptInvitation(String code);

  /// Id del usuario actual (para marcar "tú" en la lista de integrantes).
  String? get currentUserId;
}
