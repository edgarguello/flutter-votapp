import 'package:flutter/material.dart';

import '../../constants/app_strings.dart';
import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_typography.dart';

/// Empty, no-results and error all share one shape: an icon, a title, an
/// explanation of what to do next, and at most one action.
class AppStateView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final Color iconColor;

  const AppStateView({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.actionLabel,
    this.onAction,
    this.iconColor = AppColors.onSurfaceVariant,
  });

  factory AppStateView.emptyRoll({Key? key}) => AppStateView(
        key: key,
        icon: Icons.upload_file_outlined,
        title: StateStrings.emptyRollTitle,
        body: StateStrings.emptyRollBody,
      );

  factory AppStateView.emptySector({Key? key}) => AppStateView(
        key: key,
        icon: Icons.person_search_outlined,
        title: StateStrings.emptySectorTitle,
        body: StateStrings.emptySectorBody,
      );

  factory AppStateView.noResults({Key? key, VoidCallback? onClearFilters}) =>
      AppStateView(
        key: key,
        icon: Icons.filter_alt_off_outlined,
        title: StateStrings.noResultsTitle,
        body: StateStrings.noResultsBody,
        actionLabel: StateStrings.clearFilters,
        onAction: onClearFilters,
      );

  factory AppStateView.error({Key? key, VoidCallback? onRetry}) => AppStateView(
        key: key,
        icon: Icons.cloud_off_outlined,
        title: StateStrings.errorTitle,
        body: StateStrings.errorBody,
        actionLabel: StateStrings.retry,
        onAction: onRetry,
        iconColor: AppColors.error,
      );

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xxl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 40, color: iconColor),
              const SizedBox(height: AppSpacing.lg),
              Text(title,
                  style: AppTypography.sectionTitle,
                  textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.sm),
              Text(
                body,
                style: AppTypography.body
                    .copyWith(color: AppColors.onSurfaceVariant),
                textAlign: TextAlign.center,
              ),
              if (actionLabel != null && onAction != null) ...[
                const SizedBox(height: AppSpacing.xl),
                OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Skeleton rows. A spinner over an empty table tells the user nothing about
/// what is coming; rows at the real height keep the layout from jumping once
/// the data lands.
class AppTableSkeleton extends StatefulWidget {
  final int rowCount;
  const AppTableSkeleton({super.key, this.rowCount = 8});

  @override
  State<AppTableSkeleton> createState() => _AppTableSkeletonState();
}

class _AppTableSkeletonState extends State<AppTableSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: StateStrings.loadingRoll,
      liveRegion: true,
      child: FadeTransition(
        opacity: Tween<double>(begin: 0.45, end: 0.85).animate(_controller),
        child: Column(
          children: [
            for (var i = 0; i < widget.rowCount; i++)
              Container(
                height: AppSizing.tableRowHeight,
                margin: const EdgeInsets.only(bottom: 1),
                padding:
                    const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                color: AppColors.rowUnmarked,
                child: Row(
                  children: [
                    for (final width in const [40.0, 90.0, 130.0, 120.0])
                      Padding(
                        padding: const EdgeInsets.only(right: AppSpacing.md),
                        child: Container(
                          width: width - AppSpacing.md,
                          height: 10,
                          decoration: const BoxDecoration(
                            color: AppColors.surfaceContainerHigh,
                            borderRadius: AppRadius.xsBorder,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
