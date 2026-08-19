import 'package:injectable/injectable.dart';
import 'package:rxdart/rxdart.dart';

import '../entities/custom_column.dart';
import '../entities/vote_option.dart';
import '../repositories/config_repository.dart';

/// The voter table cannot render until it knows the election's vote options and
/// custom columns, so they are fetched together as one stream.
typedef ElectionConfig = ({
  List<VoteOption> voteOptions,
  List<CustomColumn> customColumns,
});

@injectable
class GetElectionConfig {
  final ConfigRepository _repository;
  const GetElectionConfig(this._repository);

  Stream<ElectionConfig> execute(String electionId) {
    return Rx.combineLatest2(
      _repository.watchVoteOptions(electionId),
      _repository.watchCustomColumns(electionId),
      (List<VoteOption> options, List<CustomColumn> columns) =>
          (voteOptions: options, customColumns: columns),
    );
  }
}
