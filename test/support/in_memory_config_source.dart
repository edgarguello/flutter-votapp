import 'package:votapp/core/constants/app_strings.dart';
import 'package:votapp/core/theme/app_colors.dart';
import 'package:votapp/features/election_config/domain/entities/custom_column.dart';
import 'package:votapp/features/election_config/domain/entities/vote_option.dart';
import 'package:votapp/features/election_config/data/sources/config_source.dart';

/// Test double for the Firestore config source. Seeds an election exactly as
/// the app does: the four default vote options and the OBS column.
class InMemoryConfigSource implements ConfigSource {
  final List<VoteOption> voteOptions = [
    for (final (index, label) in ConfigStrings.defaultVoteOptions.indexed)
      VoteOption(
        id: 'opt_$index',
        label: label,
        colorValue: _defaultColors[index].base.toARGB32(),
        order: index,
        isDefault: false,
      ),
  ];

  final List<CustomColumn> customColumns = const [
    CustomColumn(
      id: 'col_obs',
      label: ConfigStrings.defaultCustomColumnLabel,
      fieldKey: ConfigStrings.defaultCustomColumnFieldKey,
      order: 0,
      width: 150,
    ),
    CustomColumn(
      id: 'col_grupo',
      label: 'Grupo de interés',
      fieldKey: 'interestGroup',
      type: CustomColumnType.select,
      options: ['Deportes', 'Cultural', 'Académico', 'Ninguno'],
      order: 1,
      width: 140,
    ),
  ];

  @override
  Stream<List<VoteOption>> watchVoteOptions(String electionId) =>
      Stream.value(voteOptions);

  @override
  Stream<List<CustomColumn>> watchCustomColumns(String electionId) =>
      Stream.value(customColumns);

  /// Movimiento A → azul, Indeciso → gris, Movimiento B → verde, No Vota → bermellón.
  static final _defaultColors = [
    AppColors.voteOptionPalette[0],
    AppColors.voteOptionPalette[7],
    AppColors.voteOptionPalette[1],
    AppColors.voteOptionPalette[2],
  ];
}
