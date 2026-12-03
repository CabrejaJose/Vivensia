/// Rol dentro de un hogar.
enum HouseholdRole {
  owner,
  admin,
  member;

  static HouseholdRole parse(String? value) => HouseholdRole.values.firstWhere(
    (r) => r.name == value,
    orElse: () => HouseholdRole.member,
  );

  bool get canManage => this != HouseholdRole.member;
}

/// Hogar al que pertenece el usuario, con su rol.
class Household {
  const Household({
    required this.id,
    required this.name,
    required this.currencyCode,
    required this.timeZone,
    required this.myRole,
    this.isDemo = false,
  });

  final String id;
  final String name;

  /// ISO 4217 (p. ej. DOP, USD, EUR).
  final String currencyCode;

  /// Zona horaria IANA.
  final String timeZone;
  final HouseholdRole myRole;

  /// Hogar de demostración (modo sin backend).
  final bool isDemo;

  Household copyWith({String? name, String? currencyCode, String? timeZone}) =>
      Household(
        id: id,
        name: name ?? this.name,
        currencyCode: currencyCode ?? this.currencyCode,
        timeZone: timeZone ?? this.timeZone,
        myRole: myRole,
        isDemo: isDemo,
      );
}

class HouseholdMember {
  const HouseholdMember({
    required this.userId,
    required this.role,
    required this.joinedAt,
    this.displayName,
  });

  final String userId;
  final String? displayName;
  final HouseholdRole role;
  final DateTime joinedAt;
}

class HouseholdInvitation {
  const HouseholdInvitation({
    required this.id,
    required this.code,
    required this.role,
    required this.expiresAt,
  });

  final String id;

  /// 8 símbolos sin ambigüedades (sin 0/O/1/I).
  final String code;
  final HouseholdRole role;
  final DateTime expiresAt;
}
