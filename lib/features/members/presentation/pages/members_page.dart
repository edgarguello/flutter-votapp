import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/role_constants.dart';
import '../../../../core/injection/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/components/app_state_views.dart';
import '../../../auth/domain/entities/viewer.dart';
import '../../domain/entities/member.dart';
import '../bloc/members_bloc.dart';
import '../widgets/sector_editor_dialog.dart';

class MembersPage extends StatelessWidget {
  final String electionId;
  final Viewer viewer;

  /// How many voters match a sector. Comes from the roll already loaded by the
  /// shell, so the dialog can show the size of a sector before it is saved.
  final int Function(Map<String, String> sector) countFor;

  const MembersPage({
    super.key,
    required this.electionId,
    required this.viewer,
    required this.countFor,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<MembersBloc>(param1: electionId, param2: viewer)
        ..add(const LoadMembers()),
      child: _MembersView(countFor: countFor),
    );
  }
}

class _MembersView extends StatelessWidget {
  final int Function(Map<String, String> sector) countFor;
  const _MembersView({required this.countFor});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MembersBloc, MembersState>(
      listenWhen: (previous, current) =>
          current is MembersLoaded && current.errorMessage != null,
      listener: (context, state) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text((state as MembersLoaded).errorMessage!),
            behavior: SnackBarBehavior.floating,
            width: 420,
          ));
        context.read<MembersBloc>().add(const MemberErrorDismissed());
      },
      builder: (context, state) => switch (state) {
        MembersLoading() => const Center(child: CircularProgressIndicator()),
        MembersFailure(:final message) => AppStateView.error(
            onRetry: () =>
                context.read<MembersBloc>().add(const LoadMembers()),
          ).withMessage(message),
        MembersLoaded() => _loaded(context, state),
      },
    );
  }

  Widget _loaded(BuildContext context, MembersLoaded state) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.xl),
      children: [
        Text('Miembros de la elección', style: AppTypography.pageTitle),
        const SizedBox(height: AppSpacing.xs),
        Text(
          state.viewer.seesWholeRoll && state.viewer.role == Role.coordinator
              ? 'Como coordinador podés dar el rol de puntero, definir sus '
                  'sectores y decidir quién ve los conteos.'
              : 'Asigná roles, sectores y el permiso de ver los conteos.',
          style:
              AppTypography.body.copyWith(color: AppColors.onSurfaceVariant),
        ),
        const SizedBox(height: AppSpacing.xl),

        // Whoever is waiting for a role goes first: they are the reason this
        // screen gets opened, and the only item that needs a decision.
        if (state.pending.isNotEmpty) ...[
          _SectionHeader(
            title: 'Esperando rol',
            count: state.pending.length,
            highlighted: true,
          ),
          for (final member in state.pending)
            _MemberCard(member: member, state: state, countFor: countFor),
          const SizedBox(height: AppSpacing.xl),
        ],

        _SectionHeader(title: 'Equipo', count: state.assigned.length),
        if (state.assigned.isEmpty)
          Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Text('Todavía no hay nadie con rol asignado.',
                style: AppTypography.caption),
          ),
        for (final member in state.assigned)
          _MemberCard(member: member, state: state, countFor: countFor),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final int count;
  final bool highlighted;

  const _SectionHeader({
    required this.title,
    required this.count,
    this.highlighted = false,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: Row(
        children: [
          Text(title.toUpperCase(),
              style: AppTypography.tableHeader.copyWith(
                color: highlighted
                    ? AppColors.primary
                    : AppColors.onSurfaceVariant,
              )),
          const SizedBox(width: AppSpacing.sm),
          Container(
            padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.sm, vertical: 1),
            decoration: BoxDecoration(
              color: highlighted
                  ? AppColors.primaryContainer
                  : AppColors.surfaceContainerHigh,
              borderRadius: AppRadius.pillBorder,
            ),
            child: Text('$count', style: AppTypography.chipLabel),
          ),
        ],
      ),
    );
  }
}

class _MemberCard extends StatelessWidget {
  final Member member;
  final MembersLoaded state;
  final int Function(Map<String, String> sector) countFor;

  const _MemberCard({
    required this.member,
    required this.state,
    required this.countFor,
  });

  bool get _isSelf => member.uid == state.viewer.uid;

  /// A member at or above the viewer's own level is shown, but read-only: a
  /// coordinator should know who the admins are and be unable to touch them.
  bool get _editable =>
      !_isSelf && state.viewer.canModifyMemberWith(member.role);

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<MembersBloc>();
    final grantable = state.viewer.grantableRoles;

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.md),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdBorder,
        border: Border.all(
          color: member.needsRole
              ? AppColors.primary
              : AppColors.outlineVariant,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(member.displayName,
                        style: AppTypography.tableCellEmphasis),
                    Text(member.email, style: AppTypography.caption),
                  ],
                ),
              ),
              // Out of reach: no control at all, just the role as a fact.
              // Nobody edits their own role either, so a coordinator cannot
              // lock themselves out or quietly promote themselves.
              if (!_editable)
                _RoleBadge(role: member.role, isSelf: _isSelf)
              else
                // The picker only ever lists what this viewer may grant. A
                // coordinator should not even learn that "admin" is an option.
                SizedBox(
                  width: 190,
                  child: DropdownButtonFormField<Role>(
                    initialValue:
                        grantable.contains(member.role) ? member.role : null,
                    isDense: true,
                    decoration: const InputDecoration(
                      labelText: 'Rol',
                      isDense: true,
                      border:
                          OutlineInputBorder(borderRadius: AppRadius.smBorder),
                    ),
                    style: AppTypography.tableCell,
                    items: [
                      for (final role in grantable)
                        DropdownMenuItem(
                            value: role, child: Text(_roleLabel(role))),
                    ],
                    onChanged: (role) => role == null
                        ? null
                        : bloc.add(GrantMemberRole(
                            uid: member.uid,
                            currentRole: member.role,
                            role: role,
                          )),
                  ),
                ),
            ],
          ),
          if (member.role == Role.punter && _editable) ...[
            const SizedBox(height: AppSpacing.md),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(child: _sectorsSummary(context, bloc)),
                Row(
                  children: [
                    Text('Ve los conteos', style: AppTypography.caption),
                    Switch(
                      value: member.canViewCounts,
                      onChanged: (value) => bloc.add(ToggleCountsPermission(
                          uid: member.uid, canViewCounts: value)),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _sectorsSummary(BuildContext context, MembersBloc bloc) {
    final reach = member.sectors.fold(0, (sum, s) => sum + countFor(s));

    return Row(
      children: [
        Expanded(
          child: member.sectors.isEmpty
              ? Text('Sin sectores: no ve a nadie.',
                  style: AppTypography.tableCell
                      .copyWith(color: AppColors.error))
              : Text(
                  '${member.sectors.map((s) => s.values.join(' · ')).join('  +  ')}'
                  '   ($reach personas)',
                  style: AppTypography.tableCell,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
        ),
        TextButton.icon(
          icon: const Icon(Icons.tune, size: 16),
          label: const Text('Sectores'),
          onPressed: () async {
            final sectors = await showDialog<List<Map<String, String>>>(
              context: context,
              builder: (_) => SectorEditorDialog(
                member: member,
                categoryValues: state.categoryValues,
                countFor: countFor,
              ),
            );
            if (sectors != null) {
              bloc.add(
                  UpdateMemberSectors(uid: member.uid, sectors: sectors));
            }
          },
        ),
      ],
    );
  }

  static String _roleLabel(Role role) => switch (role) {
        Role.noRole => 'Sin rol',
        Role.punter => 'Puntero',
        Role.coordinator => 'Coordinador',
        Role.admin => 'Administrador',
      };
}

extension on AppStateView {
  Widget withMessage(String message) => Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [this, Text(message, style: AppTypography.caption)],
      );
}

/// A role the viewer cannot act on: shown as a plain fact, with no affordance
/// suggesting otherwise.
class _RoleBadge extends StatelessWidget {
  final Role role;
  final bool isSelf;

  const _RoleBadge({required this.role, required this.isSelf});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md, vertical: AppSpacing.sm),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: AppRadius.smBorder,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(isSelf ? Icons.person : Icons.lock_outline,
              size: 14, color: AppColors.onSurfaceVariant),
          const SizedBox(width: AppSpacing.iconGap),
          Text(
            isSelf
                ? '${_MemberCard._roleLabel(role)} · vos'
                : _MemberCard._roleLabel(role),
            style: AppTypography.tableCell
                .copyWith(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
