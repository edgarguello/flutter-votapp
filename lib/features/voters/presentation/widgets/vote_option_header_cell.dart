import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../election_config/domain/entities/vote_option.dart';

/// Header of one vote-option column. The same component in both permission
/// states: when counts are hidden the number simply is not built, and the header
/// is shorter. There is no second design.
class VoteOptionHeaderCell extends StatelessWidget {
  final VoteOption option;
  final int count;
  final bool countVisible;

  const VoteOptionHeaderCell({
    super.key,
    required this.option,
    required this.count,
    required this.countVisible,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.fromBase(option.colorValue);

    return Semantics(
      header: true,
      label: countVisible ? '${option.label}, $count personas' : option.label,
      // No fixed size: the column span owns the width and the header row owns
      // the height, so a resized column reflows the label instead of clipping it.
      child: Container(
        padding: const EdgeInsets.only(
          left: AppSpacing.xs,
          right: AppSizing.columnResizeHandleWidth,
          top: AppSpacing.xs,
          bottom: AppSpacing.xs,
        ),
        color: AppColors.surfaceContainerHigh,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 9,
              height: 9,
              decoration: BoxDecoration(
                color: color.base,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(height: 1),
            // A long option name is truncated rather than allowed to push the
            // column wider — the header grid is what keeps every row aligned.
            Flexible(
              child: Tooltip(
                message: option.label,
                child: Text(
                  option.label,
                  style: AppTypography.metricLabel,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            if (countVisible)
              Text(
                '$count',
                style: AppTypography.metricValue.copyWith(color: color.base),
              ),
          ],
        ),
      ),
    );
  }
}
