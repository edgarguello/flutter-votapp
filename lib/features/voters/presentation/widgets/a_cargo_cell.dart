import 'package:flutter/material.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';

/// "A cargo de". A punter gets a button to add themselves and nothing else;
/// a coordinator can name anyone.
class ACargoCell extends StatelessWidget {
  final List<String> names;
  final bool canAddSelf;
  final VoidCallback? onAddSelf;

  /// Coordinators and above edit the whole list, not just their own name.
  final VoidCallback? onEditAssignments;

  const ACargoCell({
    super.key,
    required this.names,
    this.canAddSelf = false,
    this.onAddSelf,
    this.onEditAssignments,
  });

  @override
  Widget build(BuildContext context) {
    final label = names.isEmpty ? VoterStrings.unassigned : names.join(', ');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Tooltip(
              message: label,
              child: Text(
                label,
                style: names.isEmpty
                    ? AppTypography.tableCell
                        .copyWith(color: AppColors.textDisabled)
                    : AppTypography.tableCell,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
              ),
            ),
          ),
          if (onEditAssignments != null) ...[
            const SizedBox(width: AppSpacing.iconGap),
            Semantics(
              button: true,
              label: 'Editar quién está a cargo',
              child: InkResponse(
                onTap: onEditAssignments,
                radius: 16,
                child: const Icon(Icons.group_outlined,
                    size: 15, color: AppColors.onSurfaceVariant),
              ),
            ),
          ] else if (canAddSelf) ...[
            const SizedBox(width: AppSpacing.iconGap),
            Semantics(
              button: true,
              label: VoterStrings.addSelf,
              child: InkWell(
                onTap: onAddSelf,
                borderRadius: AppRadius.pillBorder,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.sm, vertical: 2),
                  decoration: BoxDecoration(
                    borderRadius: AppRadius.pillBorder,
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: Text(VoterStrings.addSelf,
                      style: AppTypography.smallButtonLabel
                          .copyWith(color: AppColors.primary)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
