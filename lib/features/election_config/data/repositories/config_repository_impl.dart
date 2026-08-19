import 'package:injectable/injectable.dart';

import '../../domain/entities/custom_column.dart';
import '../../domain/entities/vote_option.dart';
import '../../domain/repositories/config_repository.dart';
import '../sources/in_memory_config_source.dart';

@LazySingleton(as: ConfigRepository)
class ConfigRepositoryImpl implements ConfigRepository {
  final InMemoryConfigSource _source;
  const ConfigRepositoryImpl(this._source);

  @override
  Stream<List<VoteOption>> watchVoteOptions(String electionId) =>
      Stream.value(_source.voteOptions);

  @override
  Stream<List<CustomColumn>> watchCustomColumns(String electionId) =>
      Stream.value(_source.customColumns);
}
