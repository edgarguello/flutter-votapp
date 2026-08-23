import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../bloc/auth_bloc.dart';

/// Where every self-registered user lands. Deliberately a dead end: no menu, no
/// data, nothing to click except signing out.
///
/// It needs no refresh button — the session watches the member document, so the
/// moment a coordinator grants a role this screen is replaced on its own.
class WaitingPage extends StatelessWidget {
  final String displayName;
  const WaitingPage({super.key, required this.displayName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.xl),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(AuthStrings.appName,
                    style: AppTypography.pageTitle
                        .copyWith(color: AppColors.primary)),
                const SizedBox(height: AppSpacing.xxl),
                const Icon(Icons.hourglass_empty,
                    size: 40, color: AppColors.onSurfaceVariant),
                const SizedBox(height: AppSpacing.lg),
                Text(MemberStrings.noRoleTitle,
                    style: AppTypography.sectionTitle,
                    textAlign: TextAlign.center),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  MemberStrings.noRoleBody,
                  style: AppTypography.body
                      .copyWith(color: AppColors.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
                  decoration: const BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: AppRadius.pillBorder,
                  ),
                  child: Text('Entraste como $displayName',
                      style: AppTypography.caption),
                ),
                const SizedBox(height: AppSpacing.xl),
                TextButton.icon(
                  icon: const Icon(Icons.logout, size: 16),
                  label: const Text(AuthStrings.signOut),
                  onPressed: () =>
                      context.read<AuthBloc>().add(const SignOutRequested()),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
