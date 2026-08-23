import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:votapp/core/constants/role_constants.dart';
import 'package:votapp/core/errors/failure.dart';
import 'package:votapp/features/auth/domain/entities/viewer.dart';
import 'package:votapp/features/members/domain/entities/member.dart';
import 'package:votapp/features/members/domain/repositories/members_repository.dart';
import 'package:votapp/features/members/domain/use_cases/grant_role.dart';
import 'package:votapp/features/members/domain/use_cases/set_member_sectors.dart';

/// Records what reached the repository, so a test can tell "was rejected" from
/// "was allowed but did nothing".
class SpyMembersRepository implements MembersRepository {
  final calls = <String>[];

  @override
  Stream<List<Member>> watchMembers(String electionId) => const Stream.empty();

  @override
  Future<Either<Failure, void>> setRole({
    required String electionId,
    required String uid,
    required Role role,
  }) async {
    calls.add('setRole:$uid:${role.name}');
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> setSectors({
    required String electionId,
    required String uid,
    required List<Map<String, String>> sectors,
  }) async {
    calls.add('setSectors:$uid:${sectors.length}');
    return const Right(null);
  }

  @override
  Future<Either<Failure, void>> setCanViewCounts({
    required String electionId,
    required String uid,
    required bool canViewCounts,
  }) async {
    calls.add('setCanViewCounts:$uid:$canViewCounts');
    return const Right(null);
  }
}

const coordinator = Viewer(
  uid: 'u_coord',
  displayName: 'Coordinadora',
  role: Role.coordinator,
  sectors: [],
);

const admin = Viewer(
  uid: 'u_admin',
  displayName: 'Admin',
  role: Role.admin,
  sectors: [],
);

const superUser = Viewer(
  uid: 'u_super',
  displayName: 'Super',
  role: Role.admin,
  sectors: [],
  isSuperUser: true,
);

void main() {
  late SpyMembersRepository repository;
  late GrantRole grantRole;

  setUp(() {
    repository = SpyMembersRepository();
    grantRole = GrantRole(repository);
  });

  /// [currentRole] is what the target holds today; [role] is what they would
  /// be moved to. Both matter.
  Future<Either<Failure, void>> grant(
    Viewer actor,
    Role role, {
    String uid = 'u_target',
    Role currentRole = Role.noRole,
  }) =>
      grantRole.execute(
        electionId: 'e1',
        uid: uid,
        currentRole: currentRole,
        role: role,
        actor: actor,
      );

  group('a coordinator', () {
    test('may grant punter', () async {
      expect((await grant(coordinator, Role.punter)).isRight(), isTrue);
      expect(repository.calls, ['setRole:u_target:punter']);
    });

    test('may take a role away', () async {
      expect((await grant(coordinator, Role.noRole)).isRight(), isTrue);
    });

    test('may NOT grant coordinator — not even their own level', () async {
      expect((await grant(coordinator, Role.coordinator)).isLeft(), isTrue);
      expect(repository.calls, isEmpty,
          reason: 'a rejected grant must never reach the repository');
    });

    test('may NOT grant admin', () async {
      expect((await grant(coordinator, Role.admin)).isLeft(), isTrue);
      expect(repository.calls, isEmpty);
    });

    test('may NOT touch another coordinator, not even to demote them',
        () async {
      final result =
          await grant(coordinator, Role.punter, currentRole: Role.coordinator);
      expect(result.isLeft(), isTrue,
          reason: 'the target role is legal, but the target is not');
      expect(repository.calls, isEmpty);
    });

    test('may NOT touch an admin', () async {
      final result =
          await grant(coordinator, Role.punter, currentRole: Role.admin);
      expect(result.isLeft(), isTrue,
          reason: 'demoting an admin is a modification like any other');
      expect(repository.calls, isEmpty);
    });

    test('may touch a punter', () async {
      final result =
          await grant(coordinator, Role.noRole, currentRole: Role.punter);
      expect(result.isRight(), isTrue);
    });
  });

  group('an admin', () {
    test('may grant coordinator and punter', () async {
      expect((await grant(admin, Role.coordinator)).isRight(), isTrue);
      expect((await grant(admin, Role.punter)).isRight(), isTrue);
    });

    test('may NOT mint another admin — only the superUser can', () async {
      expect((await grant(admin, Role.admin)).isLeft(), isTrue);
      expect(repository.calls, isEmpty);
    });

    test('may NOT touch another admin', () async {
      final result = await grant(admin, Role.punter, currentRole: Role.admin);
      expect(result.isLeft(), isTrue);
      expect(repository.calls, isEmpty);
    });

    test('may touch a coordinator', () async {
      final result =
          await grant(admin, Role.punter, currentRole: Role.coordinator);
      expect(result.isRight(), isTrue);
    });
  });

  test('the superUser may act on an admin', () async {
    final result = await grant(superUser, Role.punter, currentRole: Role.admin);
    expect(result.isRight(), isTrue);
  });

  test('the superUser may grant admin', () async {
    expect((await grant(superUser, Role.admin)).isRight(), isTrue);
  });

  test('nobody changes their own role', () async {
    final result = await grant(admin, Role.admin,
        uid: admin.uid, currentRole: Role.admin);
    expect(result.isLeft(), isTrue);
    expect(repository.calls, isEmpty,
        reason: 'self-promotion is the escalation path that matters most');
  });

  group('sectors', () {
    late SetMemberSectors setSectors;
    setUp(() => setSectors = SetMemberSectors(repository));

    Future<Either<Failure, void>> save(
            List<Map<String, String>> sectors, Viewer actor) =>
        setSectors.execute(
            electionId: 'e1', uid: 'u_target', sectors: sectors, actor: actor);

    test('a coordinator may set them', () async {
      final result = await save([
        {'career': 'IIN', 'campus': 'Central'},
      ], coordinator);
      expect(result.isRight(), isTrue);
      expect(repository.calls, ['setSectors:u_target:1']);
    });

    test('a punter may not', () async {
      const punter = Viewer(
        uid: 'u_p',
        displayName: 'Puntero',
        role: Role.punter,
        sectors: [],
      );
      expect((await save([], punter)).isLeft(), isTrue);
      expect(repository.calls, isEmpty);
    });

    test('an empty sector is rejected — it would match the whole roll',
        () async {
      final result = await save([<String, String>{}], coordinator);
      expect(result.isLeft(), isTrue);
      expect(repository.calls, isEmpty);
    });

    test('more sectors than the query can carry is rejected', () async {
      final tooMany = [
        for (var i = 0; i < SetMemberSectors.maxSectorsPerMember + 1; i++)
          {'career': 'C$i'},
      ];
      expect((await save(tooMany, coordinator)).isLeft(), isTrue,
          reason: 'Firestore caps a disjunction, so this must fail early '
              'rather than break the roll query later');
      expect(repository.calls, isEmpty);
    });
  });
}
