import 'package:injectable/injectable.dart';

import '../entities/member.dart';
import '../repositories/members_repository.dart';

@injectable
class GetMembers {
  final MembersRepository _repository;
  const GetMembers(this._repository);

  Stream<List<Member>> execute(String electionId) =>
      _repository.watchMembers(electionId);
}
