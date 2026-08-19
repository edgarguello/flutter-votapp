import 'package:injectable/injectable.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/custom_column.dart';
import '../../domain/entities/vote_option.dart';

/// Stand-in for Firestore until `flutterfire configure` is run. Seeds an
/// election exactly as the app will: the four default vote options and the OBS
/// column. Swapping this for the Firestore source must not touch any other layer.
@LazySingleton()
class InMemoryConfigSource {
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

  /// Movimiento A → azul, Indeciso → gris, Movimiento B → verde, No Vota → bermellón.
  static final _defaultColors = [
    AppColors.voteOptionPalette[0],
    AppColors.voteOptionPalette[7],
    AppColors.voteOptionPalette[1],
    AppColors.voteOptionPalette[2],
  ];
}
