import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/role_constants.dart';
import '../../../../core/injection/injection.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../auth/domain/entities/viewer.dart';
import '../../../members/domain/entities/member.dart';
import '../../../members/presentation/bloc/members_bloc.dart';
import '../../../members/presentation/pages/members_page.dart';
import '../../../voters/domain/entities/voter.dart';
import '../../../voters/presentation/pages/voters_page.dart';

/// Frame around one election. Holds the navigation and the two things both
/// screens need: the roll (to size sectors) and the team (to assign people).
///
/// Punters get no navigation at all — the roll is the whole app for them, and a
/// rail with a single destination is just chrome.
class ElectionShellPage extends StatefulWidget {
  final String electionId;
  final String electionName;
  final Viewer viewer;

  final VoidCallback onSignOut;

  const ElectionShellPage({
    super.key,
    required this.electionId,
    required this.electionName,
    required this.viewer,
    required this.onSignOut,
  });

  @override
  State<ElectionShellPage> createState() => _ElectionShellPageState();
}

class _ElectionShellPageState extends State<ElectionShellPage> {
  int _destination = 0;
  List<Voter> _roll = const [];

  /// Both screens read the same roll, so the sector sizes a coordinator sees
  /// while editing always match what the table is showing.
  int _countFor(Map<String, String> sector) {
    return _roll.where((voter) {
      return sector.entries.every((condition) => switch (condition.key) {
            'career' => voter.career == condition.value,
            'campus' => voter.campus == condition.value,
            _ => voter.customData[condition.key] == condition.value,
          });
    }).length;
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.viewer.canManageMembers) {
      return Scaffold(
        body: Column(
          children: [
            _accountBar(),
            Expanded(child: _votersPage(const [])),
          ],
        ),
      );
    }

    // The members bloc lives above both destinations: the roll needs the team
    // list to offer candidates, and switching tabs must not refetch it.
    return BlocProvider(
      create: (_) =>
          getIt<MembersBloc>(param1: widget.electionId, param2: widget.viewer)
            ..add(const LoadMembers()),
      child: BlocBuilder<MembersBloc, MembersState>(
        builder: (context, state) {
          final team = state is MembersLoaded
              ? state.members
                  .where((member) => member.role.satisfies(Role.punter))
                  .toList()
              : <Member>[];

          return Scaffold(
            body: Column(
              children: [
                _accountBar(),
                Expanded(
                  child: Row(
                    children: [
                      NavigationRail(
                        selectedIndex: _destination,
                        onDestinationSelected: (index) =>
                            setState(() => _destination = index),
                        labelType: NavigationRailLabelType.all,
                        backgroundColor: AppColors.surface,
                        destinations: [
                          const NavigationRailDestination(
                            icon: Icon(Icons.table_rows_outlined),
                            selectedIcon: Icon(Icons.table_rows),
                            label: Text('Padrón'),
                          ),
                          NavigationRailDestination(
                            icon: _MembersIcon(
                              pending: state is MembersLoaded
                                  ? state.pending.length
                                  : 0,
                            ),
                            selectedIcon: const Icon(Icons.groups),
                            label: const Text('Miembros'),
                          ),
                        ],
                      ),
                      const VerticalDivider(width: 1),
                      Expanded(
                        child: IndexedStack(
                          index: _destination,
                          children: [
                            _votersPage(team),
                            MembersPage(
                              electionId: widget.electionId,
                              viewer: widget.viewer,
                              countFor: _countFor,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _votersPage(List<Member> team) {
    return VotersPage(
      // Rebuilds the page when the acting role changes, so the table reloads
      // under the new permissions instead of reusing the previous bloc.
      key: ValueKey('${widget.viewer.uid}-${widget.viewer.role.name}'),
      electionId: widget.electionId,
      electionName: widget.electionName,
      viewer: widget.viewer,
      assignableMembers: team,
      onVotersLoaded: (voters) {
        if (!mounted || voters == _roll) return;
        setState(() => _roll = voters);
      },
    );
  }

  /// Who is signed in and how to leave. Also names the acting role, because
  /// the same screen shows different things to a punter and a coordinator and
  /// the difference should never be a guess.
  Widget _accountBar() {
    return Container(
      width: double.infinity,
      color: AppColors.surfaceContainerHigh,
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.lg, vertical: AppSpacing.sm),
      child: Row(
        children: [
          Text(widget.electionName, style: AppTypography.caption),
          const Spacer(),
          Text(
            '${widget.viewer.displayName} · ${_roleLabel(widget.viewer)}',
            style: AppTypography.caption,
          ),
          const SizedBox(width: AppSpacing.md),
          TextButton.icon(
            icon: const Icon(Icons.logout, size: 15),
            label: const Text('Salir'),
            style: TextButton.styleFrom(
                visualDensity: VisualDensity.compact,
                textStyle: AppTypography.caption),
            onPressed: widget.onSignOut,
          ),
        ],
      ),
    );
  }

  static String _roleLabel(Viewer viewer) {
    if (viewer.isSuperUser) return 'Superusuario';
    return switch (viewer.role) {
      Role.admin => 'Administrador',
      Role.coordinator => 'Coordinador',
      Role.punter => 'Puntero',
      Role.noRole => 'Sin rol',
    };
  }
}

class _MembersIcon extends StatelessWidget {
  final int pending;
  const _MembersIcon({required this.pending});

  @override
  Widget build(BuildContext context) {
    const icon = Icon(Icons.groups_outlined);
    if (pending == 0) return icon;
    // People waiting for a role are the only thing on this screen that needs
    // acting on, so they get surfaced from the navigation itself.
    return Badge(label: Text('$pending'), child: icon);
  }
}
