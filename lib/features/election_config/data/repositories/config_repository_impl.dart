import 'package:injectable/injectable.dart';

import '../../domain/entities/custom_column.dart';
import '../../domain/entities/vote_option.dart';
import '../../domain/repositories/config_repository.dart';
import '../sources/config_source.dart';

@LazySingleton(as: ConfigRepository)
class ConfigRepositoryImpl implements ConfigRepository {
  final ConfigSource _source;
  const ConfigRepositoryImpl(this._source);

  @override
  Stream<List<VoteOption>> watchVoteOptions(String electionId) =>
      _source.watchVoteOptions(electionId);

  @override
  Stream<List<CustomColumn>> watchCustomColumns(String electionId) =>
      _source.watchCustomColumns(electionId);
}
