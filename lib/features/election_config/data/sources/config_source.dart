import '../../domain/entities/custom_column.dart';
import '../../domain/entities/vote_option.dart';

abstract class ConfigSource {
  Stream<List<VoteOption>> watchVoteOptions(String electionId);
  Stream<List<CustomColumn>> watchCustomColumns(String electionId);
}
