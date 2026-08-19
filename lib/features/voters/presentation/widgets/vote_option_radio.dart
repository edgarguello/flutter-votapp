import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// The marking control. Exclusive by construction: the row holds one value, so
/// choosing an option is choosing, not toggling one of several checkboxes.
///
/// Tapping the option that is already selected clears it, which is how a mark
/// gets undone — and it is the only reason this is not a plain Radio.
class VoteOptionRadio extends StatelessWidget {
  final Color color;
  final bool selected;
  final VoidCallback onSelect;
  final String semanticLabel;

  const VoteOptionRadio({
    super.key,
    required this.color,
    required this.selected,
    required this.onSelect,
    required this.semanticLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      label: semanticLabel,
      // The cell decides the width; this only centers within whatever it gets,
      // so the control stays put when the column is resized.
      child: Center(
        child: InkResponse(
          onTap: onSelect,
          radius: AppSizing.voteRadioSize,
          focusColor: AppColors.primary.withValues(alpha: 0.16),
          hoverColor: color.withValues(alpha: 0.12),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 90),
            width: AppSizing.voteRadioSize,
            height: AppSizing.voteRadioSize,
            decoration: BoxDecoration(
              color: selected ? color : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(color: color, width: 2),
            ),
            child: selected
                ? const Icon(
                    Icons.check,
                    size: 13,
                    color: AppColors.onInverseSurface,
                  )
                : null,
          ),
        ),
      ),
    );
  }
}
