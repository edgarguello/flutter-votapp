import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../election_config/domain/entities/vote_option.dart';
import '../../domain/entities/voter.dart';

class VotersFilterBar extends StatelessWidget {
  final VotersFilter filter;
  final List<String> careers;
  final List<String> campuses;
  final List<VoteOption> voteOptions;
  final int shownCount;
  final int totalCount;
  final ValueChanged<VotersFilter> onChanged;
  final VoidCallback onClear;

  const VotersFilterBar({
    super.key,
    required this.filter,
    required this.careers,
    required this.campuses,
    required this.voteOptions,
    required this.shownCount,
    required this.totalCount,
    required this.onChanged,
    required this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSizing.topAppBarPaddingV),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdBorder,
        boxShadow: AppElevation.level1,
      ),
      child: Wrap(
        spacing: AppSpacing.md,
        runSpacing: AppSpacing.md,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          SizedBox(
            width: 280,
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Buscá por nombre o cédula',
                prefixIcon: const Icon(Icons.search, size: 18),
                isDense: true,
                filled: true,
                fillColor: AppColors.surfaceContainer,
                border: const OutlineInputBorder(
                  borderRadius: AppRadius.smBorder,
                  borderSide: BorderSide.none,
                ),
                contentPadding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.lg, vertical: 9),
              ),
              style: AppTypography.body,
              onChanged: (value) => onChanged(filter.copyWith(search: value)),
            ),
          ),
          _select(
            label: 'Carrera: todas',
            value: filter.career,
            options: careers,
            onChanged: (value) => onChanged(value == null
                ? filter.copyWith(clearCareer: true)
                : filter.copyWith(career: value)),
          ),
          _select(
            label: 'Filial: todas',
            value: filter.campus,
            options: campuses,
            onChanged: (value) => onChanged(value == null
                ? filter.copyWith(clearCampus: true)
                : filter.copyWith(campus: value)),
          ),
          _select(
            label: 'Opción de voto: todas',
            value: filter.voteOptionId,
            options: [for (final option in voteOptions) option.id],
            labelFor: (id) =>
                voteOptions.firstWhere((option) => option.id == id).label,
            onChanged: (value) => onChanged(value == null
                ? filter.copyWith(clearVoteOption: true)
                : filter.copyWith(voteOptionId: value)),
          ),
          Text(
            'Mostrando $shownCount de $totalCount',
            style:
                AppTypography.body.copyWith(color: AppColors.onSurfaceVariant),
          ),
          if (filter.isActive)
            OutlinedButton(
              onPressed: onClear,
              child: const Text(StateStrings.clearFilters),
            ),
        ],
      ),
    );
  }

  Widget _select({
    required String label,
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
    String Function(String)? labelFor,
  }) {
    return SizedBox(
      width: 190,
      child: DropdownButtonFormField<String?>(
        initialValue: value,
        isDense: true,
        decoration: const InputDecoration(
          isDense: true,
          contentPadding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md, vertical: 9),
          border: OutlineInputBorder(borderRadius: AppRadius.smBorder),
        ),
        style: AppTypography.tableCell,
        items: [
          DropdownMenuItem(value: null, child: Text(label)),
          for (final option in options)
            DropdownMenuItem(
                value: option, child: Text(labelFor?.call(option) ?? option)),
        ],
        onChanged: onChanged,
      ),
    );
  }
}
