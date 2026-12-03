import 'package:flutter_test/flutter_test.dart';
import 'package:vivensia/features/households/data/repositories/in_memory_household_repository.dart';
import 'package:vivensia/features/households/domain/entities/household.dart';
import 'package:vivensia/features/households/domain/household_validators.dart';
import 'package:vivensia/features/households/domain/repositories/household_repository.dart';

void main() {
  group('Validaciones', () {
    test('nombre del hogar', () {
      expect(validateHouseholdName('  '), HouseholdNameError.empty);
      expect(validateHouseholdName('a' * 81), HouseholdNameError.tooLong);
      expect(validateHouseholdName(' Casa '), isNull);
    });

    test('códigos de invitación', () {
      expect(normalizeInvitationCode(' abcd-2345 '), 'ABCD2345');
      expect(isValidInvitationCode('abcd 2345'), isTrue);
      expect(isValidInvitationCode('ABCD0345'), isFalse, reason: 'sin 0');
      expect(isValidInvitationCode('ABCDI345'), isFalse, reason: 'sin I');
      expect(isValidInvitationCode('ABC2345'), isFalse, reason: '7 símbolos');
    });

    test('las monedas sugeridas son ISO 4217 y sin duplicados', () {
      expect(suggestedCurrencies.toSet().length, suggestedCurrencies.length);
      for (final c in suggestedCurrencies) {
        expect(RegExp(r'^[A-Z]{3}$').hasMatch(c), isTrue, reason: c);
      }
    });
  });

  group('Reglas del hogar (repositorio en memoria = reglas del servidor)', () {
    late InMemoryHouseholdRepository owner;

    setUp(() async {
      owner = InMemoryHouseholdRepository(userId: 'ana');
      await owner.createHousehold(
        name: 'Casa',
        currencyCode: 'dop',
        timeZone: 'America/Santo_Domingo',
      );
    });

    test('quien crea es titular y la moneda se normaliza', () async {
      final [h] = await owner.fetchMyHouseholds();
      expect(h.myRole, HouseholdRole.owner);
      expect(h.currencyCode, 'DOP');
    });

    test('el último titular no puede salir ni degradarse', () async {
      final [h] = await owner.fetchMyHouseholds();
      expect(
        () => owner.leaveHousehold(h.id),
        throwsA(HouseholdFailure.lastOwner),
      );
      expect(
        () => owner.updateMemberRole(h.id, 'ana', HouseholdRole.member),
        throwsA(HouseholdFailure.lastOwner),
      );
    });

    test('nadie invita como titular', () async {
      final [h] = await owner.fetchMyHouseholds();
      expect(
        () => owner.createInvitation(h.id, role: HouseholdRole.owner),
        throwsA(HouseholdFailure.forbidden),
      );
    });

    test('una invitación es de un solo uso', () async {
      final [h] = await owner.fetchMyHouseholds();
      final inv = await owner.createInvitation(h.id);
      expect(isValidInvitationCode(inv.code), isTrue);
      expect(await owner.fetchInvitations(h.id), hasLength(1));
      // El titular ya es integrante.
      expect(
        () => owner.acceptInvitation(inv.code),
        throwsA(HouseholdFailure.alreadyMember),
      );
      await owner.revokeInvitation(inv.id);
      expect(await owner.fetchInvitations(h.id), isEmpty);
      expect(
        () => owner.acceptInvitation(inv.code),
        throwsA(HouseholdFailure.invalidCode),
      );
    });
  });
}
