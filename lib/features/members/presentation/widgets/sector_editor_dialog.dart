import 'package:flutter/material.dart';

import '../../../../core/constants/firebase_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../domain/entities/member.dart';

/// Builds the sectors a punter may work. A sector is a combination of category
/// values: carrera IIN + filial Central, or just carrera Medicina. A punter can
/// hold several, and sees everyone matching any of them.
class SectorEditorDialog extends StatefulWidget {
  final Member member;
  final Map<String, List<String>> categoryValues;

  /// How many voters fall in a given sector. Shown before confirming so nobody
  /// hands one person four thousand people by accident.
  final int Function(Map<String, String> sector) countFor;

  const SectorEditorDialog({
    super.key,
    required this.member,
    required this.categoryValues,
    required this.countFor,
  });

  @override
  State<SectorEditorDialog> createState() => _SectorEditorDialogState();
}

class _SectorEditorDialogState extends State<SectorEditorDialog> {
  late final List<Map<String, String>> _sectors =
      widget.member.sectors.map((sector) => {...sector}).toList();

  String? _draftCareer;
  String? _draftCampus;

  bool get _draftIsEmpty => _draftCareer == null && _draftCampus == null;

  void _addDraft() {
    setState(() {
      _sectors.add({
        FirestoreFields.career: ?_draftCareer,
        FirestoreFields.campus: ?_draftCampus,
      });
      _draftCareer = null;
      _draftCampus = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final careers = widget.categoryValues[FirestoreFields.career] ?? const [];
    final campuses = widget.categoryValues[FirestoreFields.campus] ?? const [];

    return AlertDialog(
      title: Text('Sectores de ${widget.member.displayName}',
          style: AppTypography.sectionTitle),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Va a ver a todas las personas que caigan en cualquiera de estos '
              'sectores. Dentro de un sector las condiciones se combinan.',
              style: AppTypography.caption,
            ),
            const SizedBox(height: AppSpacing.lg),
            if (_sectors.isEmpty)
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainer,
                  borderRadius: AppRadius.smBorder,
                ),
                child: Text('Sin sectores: no va a ver a nadie.',
                    style: AppTypography.tableCell
                        .copyWith(color: AppColors.onSurfaceVariant)),
              ),
            for (final (index, sector) in _sectors.indexed)
              _SectorRow(
                sector: sector,
                count: widget.countFor(sector),
                onRemove: () => setState(() => _sectors.removeAt(index)),
              ),
            const Divider(height: AppSpacing.xl),
            Text('Agregar sector', style: AppTypography.tableHeader),
            const SizedBox(height: AppSpacing.sm),
            Row(
              children: [
                Expanded(
                  child: _picker(
                    label: 'Carrera',
                    value: _draftCareer,
                    options: careers,
                    onChanged: (value) => setState(() => _draftCareer = value),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: _picker(
                    label: 'Filial',
                    value: _draftCampus,
                    options: campuses,
                    onChanged: (value) => setState(() => _draftCampus = value),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                FilledButton(
                  onPressed: _draftIsEmpty ? null : _addDraft,
                  child: const Text('Agregar'),
                ),
              ],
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
          onPressed: () => Navigator.of(context).pop(_sectors),
          child: const Text('Guardar'),
        ),
      ],
    );
  }

  Widget _picker({
    required String label,
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return DropdownButtonFormField<String?>(
      initialValue: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        border: const OutlineInputBorder(borderRadius: AppRadius.smBorder),
      ),
      style: AppTypography.tableCell,
      items: [
        DropdownMenuItem(value: null, child: Text('$label: cualquiera')),
        for (final option in options)
          DropdownMenuItem(value: option, child: Text(option)),
      ],
      onChanged: onChanged,
    );
  }
}

class _SectorRow extends StatelessWidget {
  final Map<String, String> sector;
  final int count;
  final VoidCallback onRemove;

  const _SectorRow({
    required this.sector,
    required this.count,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Wrap(
              spacing: AppSpacing.xs,
              children: [
                for (final entry in sector.entries)
                  Chip(
                    label: Text('${_label(entry.key)}: ${entry.value}',
                        style: AppTypography.chipLabel),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ),
          Text('$count personas', style: AppTypography.caption),
          IconButton(
            icon: const Icon(Icons.close, size: 18),
            tooltip: 'Quitar sector',
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }

  static String _label(String categoryId) => switch (categoryId) {
        FirestoreFields.career => 'Carrera',
        FirestoreFields.campus => 'Filial',
        _ => categoryId,
      };
}
