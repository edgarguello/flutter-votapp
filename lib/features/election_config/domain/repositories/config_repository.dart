import '../entities/custom_column.dart';
import '../entities/vote_option.dart';

abstract class ConfigRepository {
  Stream<List<VoteOption>> watchVoteOptions(String electionId);
  Stream<List<CustomColumn>> watchCustomColumns(String electionId);
}
