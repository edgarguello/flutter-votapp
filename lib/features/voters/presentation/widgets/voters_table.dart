import 'package:flutter/material.dart';
import 'package:two_dimensional_scrollables/two_dimensional_scrollables.dart';

import '../../../../core/constants/app_strings.dart';
import '../../../../core/constants/firebase_constants.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/theme/components/editable_text_cell.dart';
import '../../../auth/domain/entities/viewer.dart';
import '../../../election_config/domain/entities/custom_column.dart';
import '../../../election_config/domain/entities/vote_option.dart';
import '../../domain/entities/voter.dart';
import 'a_cargo_cell.dart';
import 'column_resize_handle.dart';
import 'vote_option_header_cell.dart';
import 'vote_option_radio.dart';

/// The voter roll.
///
/// Columns are built from the election's configuration — vote options and custom
/// columns come from the backend, so nothing is hardcoded beyond the fixed
/// identity fields. The header row and the identity + vote block are pinned:
/// while scrolling sideways you must always know whose row you are marking.
class VotersTable extends StatefulWidget {
  final List<Voter> voters;
  final List<VoteOption> voteOptions;
  final List<CustomColumn> customColumns;
  final Map<String, int> counts;
  final Viewer viewer;
  final void Function(String voterId, String? voteOptionId) onSetOption;
  final void Function(String voterId) onAddSelf;
  final void Function(Voter voter)? onEditAssignments;
  final void Function(String voterId, String fieldKey, String value)
  onEditField;

  const VotersTable({
    super.key,
    required this.voters,
    required this.voteOptions,
    required this.customColumns,
    required this.counts,
    required this.viewer,
    required this.onSetOption,
    required this.onAddSelf,
    required this.onEditField,
    this.onEditAssignments,
  });

  @override
  State<VotersTable> createState() => _VotersTableState();
}

class _VotersTableState extends State<VotersTable> {
  /// Column 0..5 is the identity block — N°, cédula, apellido, nombre, carrera,
  /// filial — then one column per vote option, then the scrolling block.
  ///
  /// Carrera and filial sit before the options on purpose: a punter works a
  /// sector, so knowing which one a row belongs to is part of reading the row,
  /// and it has to survive scrolling sideways just like the name does.
  static const _identityColumns = 6;

  /// Widths the user has dragged, by column index. Absent means the column is
  /// still at its designed width.
  final Map<int, double> _widthOverrides = {};

  List<VoteOption> get voteOptions => widget.voteOptions;
  List<CustomColumn> get customColumns => widget.customColumns;
  List<Voter> get voters => widget.voters;
  Viewer get viewer => widget.viewer;
  Map<String, int> get counts => widget.counts;

  int get _pinnedColumnCount => _identityColumns + voteOptions.length;

  int get _columnCount => _pinnedColumnCount + 3 + customColumns.length;

  double get _headerHeight => viewer.seesCounts
      ? AppSizing.tableHeaderHeightWithCounts
      : AppSizing.tableHeaderHeightNoCounts;

  void _resizeColumn(int column, double delta) {
    setState(() {
      final current = _widthOverrides[column] ?? _defaultWidth(column);
      _widthOverrides[column] = (current + delta).clamp(
        AppSizing.minColumnWidth,
        AppSizing.maxColumnWidth,
      );
    });
  }

  void _resetColumn(int column) =>
      setState(() => _widthOverrides.remove(column));

  @override
  Widget build(BuildContext context) {
    return TableView.builder(
      pinnedRowCount: 1,
      pinnedColumnCount: _pinnedColumnCount,
      columnCount: _columnCount,
      rowCount: voters.length + 1,
      columnBuilder: _buildColumnSpan,
      rowBuilder: _buildRowSpan,
      cellBuilder: _buildCell,
    );
  }

  double _defaultWidth(int index) => switch (index) {
    0 => AppSizing.colNumber,
    1 => AppSizing.colCedula,
    2 => AppSizing.colApellido,
    3 => AppSizing.colNombre,
    _ when index < _pinnedColumnCount => AppSizing.voteOptionColumnWidth,
    _ => _trailingWidth(index - _pinnedColumnCount),
  };

  TableSpan _buildColumnSpan(int index) {
    final width = _widthOverrides[index] ?? _defaultWidth(index);

    return TableSpan(
      extent: FixedTableSpanExtent(width),
      // A heavier rule closes the pinned block, so the eye knows where the
      // identity ends and the scrolling data begins.
      backgroundDecoration: index == _pinnedColumnCount - 1
          ? const TableSpanDecoration(
              border: TableSpanBorder(
                trailing: BorderSide(
                  color: AppSizing.stickyDividerColor,
                  width: AppSizing.stickyDividerWidth,
                ),
              ),
            )
          : null,
    );
  }

  double _trailingWidth(int offset) {
    if (offset == 0) return AppSizing.colTelefono;
    if (offset == 1) return AppSizing.colACargo;
    final columnIndex = offset - 2;
    if (columnIndex < customColumns.length) {
      return customColumns[columnIndex].width;
    }
    return AppSizing.colActualizado;
  }

  TableSpan _buildRowSpan(int index) {
    if (index == 0) {
      return TableSpan(
        extent: FixedTableSpanExtent(_headerHeight),
        backgroundDecoration: const TableSpanDecoration(
          color: AppColors.surfaceContainerHigh,
        ),
      );
    }

    return TableSpan(
      extent: const FixedTableSpanExtent(AppSizing.tableRowHeight),
      backgroundDecoration: TableSpanDecoration(
        color: _tintOf(voters[index - 1]),
        border: const TableSpanBorder(
          trailing: BorderSide(color: AppColors.outlineVariant, width: 0.5),
        ),
      ),
    );
  }

  Color _tintOf(Voter voter) {
    final optionId = voter.voteOptionId;
    if (optionId == null) return AppColors.rowUnmarked;
    final option = voteOptions
        .where((option) => option.id == optionId)
        .firstOrNull;
    if (option == null) return AppColors.rowUnmarked;
    return AppColors.fromBase(option.colorValue).tint;
  }

  TableViewCell _buildCell(BuildContext context, TableVicinity vicinity) {
    if (vicinity.row == 0) {
      return TableViewCell(child: _resizableHeader(vicinity.column));
    }
    return TableViewCell(
      child: _bodyFor(voters[vicinity.row - 1], vicinity.column),
    );
  }

  /// Every header carries its own resize grip on the trailing edge.
  Widget _resizableHeader(int column) {
    return Stack(
      children: [
        Positioned.fill(child: _headerFor(column)),
        Positioned(
          top: 0,
          bottom: 0,
          right: 0,
          child: ColumnResizeHandle(
            height: _headerHeight,
            onDelta: (delta) => _resizeColumn(column, delta),
            onReset: () => _resetColumn(column),
          ),
        ),
      ],
    );
  }

  Widget _headerFor(int column) {
    if (column < _identityColumns) {
      return _headerLabel(const [
        'N°',
        'CÉDULA',
        'APELLIDO',
        'NOMBRE',
        'CARRERA',
        'FILIAL',
      ][column]);
    }
    if (column < _pinnedColumnCount) {
      final option = voteOptions[column - _identityColumns];
      return VoteOptionHeaderCell(
        option: option,
        count: counts[option.id] ?? 0,
        countVisible: viewer.seesCounts,
      );
    }

    final offset = column - _pinnedColumnCount;
    final label = switch (offset) {
      0 => 'TELÉFONO',
      1 => 'A CARGO DE',
      _ =>
        offset - 2 < customColumns.length
            ? customColumns[offset - 2].label.toUpperCase()
            : 'ACTUALIZADO',
    };
    return _headerLabel(label);
  }

  Widget _bodyFor(Voter voter, int column) {
    if (column < _identityColumns) {
      return switch (column) {
        0 => _text(
          '${voter.number}',
          style: AppTypography.tableCell.copyWith(
            color: AppColors.onSurfaceVariant,
          ),
        ),
        1 => _text(voter.nationalId, style: AppTypography.tableCellMonospace),
        2 => _text(voter.lastName, style: AppTypography.tableCellEmphasis),
        3 => _text(voter.firstName),
        4 => _text(voter.career),
        _ => _text(voter.campus),
      };
    }

    if (column < _pinnedColumnCount) {
      final option = voteOptions[column - _identityColumns];
      final selected = voter.voteOptionId == option.id;
      return VoteOptionRadio(
        color: AppColors.fromBase(option.colorValue).base,
        selected: selected,
        semanticLabel: 'Marcar a ${voter.fullName} como ${option.label}',
        // Tapping the option already selected clears it — that is how a mark
        // gets undone, and with it the automatic assignment.
        onSelect: () =>
            widget.onSetOption(voter.id, selected ? null : option.id),
      );
    }

    final offset = column - _pinnedColumnCount;
    return switch (offset) {
      0 => EditableTextCell(
        value: voter.phone ?? '',
        editable: viewer.canEditPhone,
        semanticLabel: 'Teléfono de ${voter.fullName}',
        onSubmitted: (value) =>
            widget.onEditField(voter.id, FirestoreFields.phone, value),
      ),
      1 => ACargoCell(
        names: voter.assignedToNames,
        canAddSelf: !voter.isHandledBy(viewer.uid),
        onAddSelf: () => widget.onAddSelf(voter.id),
      ),
      _ =>
        offset - 2 < customColumns.length
            ? _customCell(voter, customColumns[offset - 2])
            : _updatedCell(voter),
    };
  }

  Widget _customCell(Voter voter, CustomColumn column) {
    final editable =
        column.fieldKey == ConfigStrings.defaultCustomColumnFieldKey
        ? viewer.canEditObs
        : viewer.canEditElectionColumns;
    return EditableTextCell(
      value: voter.customData[column.fieldKey] ?? '',
      editable: editable,
      semanticLabel: '${column.label} de ${voter.fullName}',
      onSubmitted: (value) =>
          widget.onEditField(voter.id, column.fieldKey, value),
    );
  }

  Widget _updatedCell(Voter voter) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            voter.updatedByName ?? '—',
            style: AppTypography.caption,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (voter.updatedAt != null)
            Text(_relative(voter.updatedAt!), style: AppTypography.caption),
        ],
      ),
    );
  }

  Widget _headerLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.md,
        right: AppSizing.columnResizeHandleWidth,
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: AppTypography.tableHeader,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  /// Every text cell truncates rather than wraps: the row height is fixed, and a
  /// long compound surname must not push the grid out of alignment.
  Widget _text(String value, {TextStyle? style}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Tooltip(
          message: value,
          child: Text(
            value,
            style: style ?? AppTypography.tableCell,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            softWrap: false,
          ),
        ),
      ),
    );
  }

  static String _relative(DateTime moment) {
    final delta = DateTime.now().difference(moment);
    if (delta.inMinutes < 1) return 'recién';
    if (delta.inHours < 1) return 'hace ${delta.inMinutes} min';
    if (delta.inDays < 1) return 'hace ${delta.inHours} h';
    return 'hace ${delta.inDays} d';
  }
}
