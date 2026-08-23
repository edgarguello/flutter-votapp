import '../../../../core/constants/role_constants.dart';
import '../../domain/entities/member.dart';

abstract class MembersSource {
  Stream<List<Member>> watch(String electionId);
  Future<void> setRole({
    required String electionId,
    required String uid,
    required Role role,
  });
  Future<void> setSectors({
    required String electionId,
    required String uid,
    required List<Map<String, String>> sectors,
  });
  Future<void> setCanViewCounts({
    required String electionId,
    required String uid,
    required bool canViewCounts,
  });
}
