import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../members/domain/entities/member.dart';
import '../../domain/entities/voter.dart';

/// What a coordinator changed in one voter's "a cargo de". Returned instead of
/// applied directly so the dialog stays free of the bloc.
typedef AssignmentChanges = ({
  List<Member> added,
  List<({String uid, String name})> removed,
});

/// Assign and unassign the people responsible for one voter.
class AssignmentDialog extends StatefulWidget {
  final Voter voter;
  final List<Member> candidates;

  const AssignmentDialog({
    super.key,
    required this.voter,
    required this.candidates,
  });

  @override
  State<AssignmentDialog> createState() => _AssignmentDialogState();
}

class _AssignmentDialogState extends State<AssignmentDialog> {
  final _added = <Member>[];
  final _removed = <({String uid, String name})>[];

  /// Names currently on the voter, minus what is staged for removal, plus what
  /// is staged for addition. Nothing is written until Guardar.
  List<({String uid, String name})> get _current {
    final existing = <({String uid, String name})>[
      for (final (index, uid) in widget.voter.assignedToIds.indexed)
        (
          uid: uid,
          name: index < widget.voter.assignedToNames.length
              ? widget.voter.assignedToNames[index]
              : uid,
        ),
    ];
    return [
      ...existing.where((entry) => !_removed.any((r) => r.uid == entry.uid)),
      for (final member in _added) (uid: member.uid, name: member.displayName),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final assignedIds = _current.map((entry) => entry.uid).toSet();
    final available = widget.candidates
        .where((member) => !assignedIds.contains(member.uid))
        .toList();

    return AlertDialog(
      title: Text('A cargo de ${widget.voter.fullName}',
          style: AppTypography.sectionTitle),
      content: SizedBox(
        width: 460,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_current.isEmpty)
              Text('Nadie a cargo todavía.', style: AppTypography.caption)
            else
              Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: [
                  for (final entry in _current)
                    InputChip(
                      label: Text(entry.name, style: AppTypography.tableCell),
                      onDeleted: () => setState(() {
                        _added.removeWhere((m) => m.uid == entry.uid);
                        if (widget.voter.assignedToIds.contains(entry.uid)) {
                          _removed.add(entry);
                        }
                      }),
                    ),
                ],
              ),
            const SizedBox(height: AppSpacing.lg),
            const Divider(height: 1),
            const SizedBox(height: AppSpacing.lg),
            Text('Agregar', style: AppTypography.tableHeader),
            const SizedBox(height: AppSpacing.sm),
            if (available.isEmpty)
              Text('No queda nadie más para asignar.',
                  style: AppTypography.caption)
            else
              DropdownButtonFormField<Member>(
                isExpanded: true,
                decoration: const InputDecoration(
                  isDense: true,
                  hintText: 'Elegí a alguien del equipo',
                  border: OutlineInputBorder(borderRadius: AppRadius.smBorder),
                ),
                style: AppTypography.tableCell,
                items: [
                  for (final member in available)
                    DropdownMenuItem(
                      value: member,
                      child: Text('${member.displayName}  ·  '
                          '${member.role.name}'),
                    ),
                ],
                onChanged: (member) => member == null
                    ? null
                    : setState(() {
                        _removed.removeWhere((r) => r.uid == member.uid);
                        _added.add(member);
                      }),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context)
              .pop((added: _added, removed: _removed)),
          child: const Text('Guardar'),
        ),
      ],
      backgroundColor: AppColors.surface,
    );
  }
}
