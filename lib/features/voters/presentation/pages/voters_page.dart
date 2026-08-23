import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/injection/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/components/app_state_views.dart';
import '../../domain/entities/voter.dart';
import '../../../auth/domain/entities/viewer.dart';
import '../../../members/domain/entities/member.dart';
import '../bloc/voters_bloc.dart';
import '../widgets/assignment_dialog.dart';
import '../widgets/voters_filter_bar.dart';
import '../widgets/voters_table.dart';

class VotersPage extends StatelessWidget {
  final String electionId;
  final String electionName;
  final Viewer viewer;

  /// Who a coordinator may put in charge of a voter. Empty for punters, who can
  /// only ever add themselves.
  final List<Member> assignableMembers;

  /// Lets the shell keep a live count of how many voters a sector reaches.
  final ValueChanged<List<Voter>>? onVotersLoaded;

  const VotersPage({
    super.key,
    required this.electionId,
    required this.electionName,
    required this.viewer,
    this.assignableMembers = const [],
    this.onVotersLoaded,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<VotersBloc>(param1: electionId, param2: viewer)
        ..add(const LoadVoters()),
      child: _VotersView(
        electionName: electionName,
        assignableMembers: assignableMembers,
        onVotersLoaded: onVotersLoaded,
      ),
    );
  }
}

class _VotersView extends StatefulWidget {
  final String electionName;
  final List<Member> assignableMembers;
  final ValueChanged<List<Voter>>? onVotersLoaded;

  const _VotersView({
    required this.electionName,
    required this.assignableMembers,
    this.onVotersLoaded,
  });

  @override
  State<_VotersView> createState() => _VotersViewState();
}

class _VotersViewState extends State<_VotersView> {
  bool _explainerVisible = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocConsumer<VotersBloc, VotersState>(
        listenWhen: (previous, current) => current is VotersLoaded,
        listener: (context, state) {
          final loaded = state as VotersLoaded;
          widget.onVotersLoaded?.call(loaded.allVoters);

          final message = loaded.toastMessage;
          if (message == null) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(SnackBar(
              content: Text(message),
              behavior: SnackBarBehavior.floating,
              width: 360,
              duration: const Duration(milliseconds: 2200),
            ));
          context.read<VotersBloc>().add(const ToastDismissed());
        },
        builder: (context, state) => switch (state) {
          VotersLoading() => const Center(child: AppTableSkeleton()),
          VotersError(:final message) => AppStateView.error(
              onRetry: () => context.read<VotersBloc>().add(const LoadVoters()),
            ).withMessage(message),
          VotersLoaded() => _loaded(context, state),
        },
      ),
    );
  }

  Widget _loaded(BuildContext context, VotersLoaded state) {
    final bloc = context.read<VotersBloc>();

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: AppSizing.cardMaxWidth),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _TopBar(
                electionName: widget.electionName,
                viewer: state.viewer,
              ),
              const SizedBox(height: AppSpacing.xl),
              _AccessBanner(viewer: state.viewer),
              if (_explainerVisible && !state.viewer.seesWholeRoll) ...[
                const SizedBox(height: AppSpacing.md),
                _Explainer(
                    onDismiss: () => setState(() => _explainerVisible = false)),
              ],
              const SizedBox(height: AppSpacing.xl),
              VotersFilterBar(
                filter: state.filter,
                careers: _distinct(state, (voter) => voter.career),
                campuses: _distinct(state, (voter) => voter.campus),
                voteOptions: state.voteOptions,
                shownCount: state.visibleVoters.length,
                totalCount: state.allVoters.length,
                onChanged: (filter) => bloc.add(FilterChanged(filter)),
                onClear: () => bloc.add(const ClearFilters()),
              ),
              const SizedBox(height: AppSpacing.xl),
              Expanded(child: _tableArea(context, state, bloc)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tableArea(
    BuildContext context,
    VotersLoaded state,
    VotersBloc bloc,
  ) {
    final Widget content;
    if (state.rollIsEmpty) {
      content = AppStateView.emptyRoll();
    } else if (state.sectorIsEmpty) {
      content = AppStateView.emptySector();
    } else if (state.filteredToNothing) {
      content =
          AppStateView.noResults(onClearFilters: () => bloc.add(const ClearFilters()));
    } else {
      content = VotersTable(
        voters: state.visibleVoters,
        voteOptions: state.voteOptions,
        customColumns: state.customColumns,
        counts: state.counts,
        viewer: state.viewer,
        onSetOption: (voterId, optionId) => bloc
            .add(SetVoterOption(voterId: voterId, voteOptionId: optionId)),
        onAddSelf: (voterId) => bloc.add(AddSelfToCharge(voterId)),
        onEditField: (voterId, fieldKey, value) => bloc.add(
          EditVoterField(voterId: voterId, fieldKey: fieldKey, value: value),
        ),
        onEditAssignments: state.viewer.canAssignAnyone
            ? (voter) => _editAssignments(context, bloc, voter)
            : null,
      );
    }

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdBorder,
        boxShadow: AppElevation.level1,
      ),
      child: content,
    );
  }

  Future<void> _editAssignments(
    BuildContext context,
    VotersBloc bloc,
    Voter voter,
  ) async {
    final changes = await showDialog<AssignmentChanges>(
      context: context,
      builder: (_) => AssignmentDialog(
        voter: voter,
        candidates: widget.assignableMembers,
      ),
    );
    if (changes == null) return;

    for (final member in changes.added) {
      bloc.add(AssignMemberToVoter(
        voterId: voter.id,
        memberId: member.uid,
        memberName: member.displayName,
      ));
    }
    for (final entry in changes.removed) {
      bloc.add(UnassignMemberFromVoter(
        voterId: voter.id,
        memberId: entry.uid,
        memberName: entry.name,
      ));
    }
  }

  List<String> _distinct(VotersLoaded state, String Function(dynamic) selector) {
    final values = state.allVoters.map(selector).toSet().toList()..sort();
    return values;
  }
}

class _TopBar extends StatelessWidget {
  final String electionName;
  final Viewer viewer;
  const _TopBar({required this.electionName, required this.viewer});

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
      child: Row(
        children: [
          Text('Votapp',
              style: AppTypography.pageTitle.copyWith(color: AppColors.primary)),
          const SizedBox(width: AppSpacing.md),
          Container(width: 1, height: 20, color: AppColors.outlineVariant),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Text(electionName,
                style: AppTypography.body
                    .copyWith(color: AppColors.onSurfaceVariant)),
          ),
          CircleAvatar(
            radius: AppSizing.avatarDiameter / 2,
            backgroundColor: AppColors.primaryContainer,
            child: Text(
              _initials(viewer.displayName),
              style: AppTypography.chipLabel
                  .copyWith(color: AppColors.onPrimaryContainer),
            ),
          ),
        ],
      ),
    );
  }

  static String _initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.characters.take(2).toString();
    return '${parts.first.characters.first}${parts.last.characters.first}'
        .toUpperCase();
  }
}

class _AccessBanner extends StatelessWidget {
  final Viewer viewer;
  const _AccessBanner({required this.viewer});

  @override
  Widget build(BuildContext context) {
    final sectors = viewer.sectors
        .map((sector) => sector.values.join(' · '))
        .join('  +  ');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: const BoxDecoration(
        color: AppColors.primaryContainer,
        borderRadius: AppRadius.smBorder,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            viewer.seesWholeRoll
                ? 'Vista coordinador: ves el padrón completo y podés editar todas las columnas.'
                : 'Vista puntero: ves a todas las personas de tus sectores habilitados. '
                    'Marcás el voto, editás OBS, y en "a cargo de" solo podés agregarte a vos mismo.',
            style: AppTypography.tableCell
                .copyWith(color: AppColors.onPrimaryContainer),
          ),
          if (!viewer.seesWholeRoll && sectors.isNotEmpty) ...[
            const SizedBox(height: AppSpacing.iconGap),
            Text(
              'Tus sectores habilitados (los define un coordinador, no se elige acá): $sectors',
              style: AppTypography.caption
                  .copyWith(color: AppColors.onPrimaryContainer),
            ),
          ],
        ],
      ),
    );
  }
}

class _Explainer extends StatelessWidget {
  final VoidCallback onDismiss;
  const _Explainer({required this.onDismiss});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.smBorder,
        border: Border.all(color: AppColors.outlineVariant),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline, size: 18, color: AppColors.primary),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Text(VoterStrings.markingTakesChargeExplainer,
                style: AppTypography.tableCell),
          ),
          TextButton(
              onPressed: onDismiss, child: const Text(VoterStrings.understood)),
        ],
      ),
    );
  }
}

extension on AppStateView {
  /// Keeps the designed copy but shows the real failure underneath it, so a
  /// support conversation has something concrete to work with.
  Widget withMessage(String message) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          this,
          Text(message, style: AppTypography.caption),
        ],
      );
}
