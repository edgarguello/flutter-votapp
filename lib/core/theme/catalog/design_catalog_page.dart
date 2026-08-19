import 'package:flutter/material.dart';

import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_typography.dart';
import '../components/app_state_views.dart';
import '../components/editable_text_cell.dart';

/// Internal catalog of every design token. Not part of the product: it exists so
/// the whole system can be seen at once and checked for drift before the tokens
/// get spread across fifteen screens.
class DesignCatalogPage extends StatelessWidget {
  const DesignCatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: AppSizing.cardMaxWidth),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.xl),
            children: const [
              _Header(),
              SizedBox(height: AppSpacing.xl),
              _Section(title: 'Colores', child: _ColorSwatches()),
              _Section(title: 'Opciones de voto', child: _VoteOptionPalette()),
              _Section(title: 'Tipografía', child: _TypeSpecimens()),
              _Section(title: 'Espaciado', child: _SpacingScale()),
              _Section(title: 'Radios', child: _RadiusScale()),
              _Section(title: 'Elevación', child: _Elevations()),
              _Section(title: 'Alto de fila', child: _RowHeights()),
              _Section(title: 'Celda editable', child: _EditableCells()),
              _Section(title: 'Estados', child: _StateViews()),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Catálogo de diseño', style: AppTypography.pageTitle),
        const SizedBox(height: AppSpacing.xs),
        Text(
          'Pantalla interna. Todos los tokens del sistema en un solo lugar.',
          style: AppTypography.body.copyWith(color: AppColors.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  const _Section({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.xl),
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: const BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.mdBorder,
        boxShadow: AppElevation.level1,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: AppTypography.sectionTitle),
          const SizedBox(height: AppSpacing.lg),
          child,
        ],
      ),
    );
  }
}

class _ColorSwatches extends StatelessWidget {
  const _ColorSwatches();

  static const _entries = <(String, Color)>[
    ('primary', AppColors.primary),
    ('primaryContainer', AppColors.primaryContainer),
    ('appBackground', AppColors.appBackground),
    ('surface', AppColors.surface),
    ('surfaceContainer', AppColors.surfaceContainer),
    ('surfaceContainerHigh', AppColors.surfaceContainerHigh),
    ('onSurface', AppColors.onSurface),
    ('onSurfaceVariant', AppColors.onSurfaceVariant),
    ('textDisabled', AppColors.textDisabled),
    ('outline', AppColors.outline),
    ('outlineVariant', AppColors.outlineVariant),
    ('error', AppColors.error),
    ('rowUnmarked', AppColors.rowUnmarked),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        for (final (name, color) in _entries)
          SizedBox(
            width: 150,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 48,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: AppRadius.smBorder,
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(name, style: AppTypography.caption),
                Text(
                  '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
                  style: AppTypography.caption,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _VoteOptionPalette extends StatelessWidget {
  const _VoteOptionPalette();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cada opción son tres valores: base, tinte de fila y texto sobre el tinte. '
          'Las filas de abajo muestran el tinte al ancho real, que es como se ve en el padrón.',
          style: AppTypography.caption,
        ),
        const SizedBox(height: AppSpacing.md),
        for (final option in AppColors.voteOptionPalette)
          Container(
            height: AppSizing.tableRowHeight,
            margin: const EdgeInsets.only(bottom: 1),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
            color: option.tint,
            child: Row(
              children: [
                Container(
                  width: 9,
                  height: 9,
                  decoration: BoxDecoration(
                    color: option.base,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: AppSpacing.iconGap),
                SizedBox(
                  width: 160,
                  child: Text(
                    option.name,
                    style: AppTypography.tableCellEmphasis
                        .copyWith(color: option.textOnTint),
                  ),
                ),
                Text(
                  'ACOSTA FARIÑA, Rudy Francisco',
                  style:
                      AppTypography.tableCell.copyWith(color: option.textOnTint),
                ),
                const Spacer(),
                Container(
                  width: AppSizing.voteRadioSize,
                  height: AppSizing.voteRadioSize,
                  decoration: BoxDecoration(
                    color: option.base,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.check,
                      size: 14, color: AppColors.onInverseSurface),
                ),
              ],
            ),
          ),
        Container(
          height: AppSizing.tableRowHeight,
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
          color: AppColors.rowUnmarked,
          child: Row(
            children: [
              Text('Sin marcar',
                  style: AppTypography.tableCell
                      .copyWith(color: AppColors.onSurfaceVariant)),
            ],
          ),
        ),
      ],
    );
  }
}

class _TypeSpecimens extends StatelessWidget {
  const _TypeSpecimens();

  static const _entries = <(String, TextStyle)>[
    ('pageTitle', AppTypography.pageTitle),
    ('sectionTitle', AppTypography.sectionTitle),
    ('tableHeader', AppTypography.tableHeader),
    ('tableCell', AppTypography.tableCell),
    ('tableCellEmphasis', AppTypography.tableCellEmphasis),
    ('tableCellMonospace', AppTypography.tableCellMonospace),
    ('body', AppTypography.body),
    ('caption', AppTypography.caption),
    ('buttonLabel', AppTypography.buttonLabel),
    ('smallButtonLabel', AppTypography.smallButtonLabel),
    ('chipLabel', AppTypography.chipLabel),
    ('metricValue', AppTypography.metricValue),
    ('metricLabel', AppTypography.metricLabel),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (name, style) in _entries)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                SizedBox(
                  width: 180,
                  child: Text(name, style: AppTypography.caption),
                ),
                Expanded(
                  child: Text('ACOSTA FARIÑA · 5148024 · 122', style: style),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SpacingScale extends StatelessWidget {
  const _SpacingScale();

  static const _entries = <(String, double)>[
    ('xs', AppSpacing.xs),
    ('sm', AppSpacing.sm),
    ('md', AppSpacing.md),
    ('lg', AppSpacing.lg),
    ('xl', AppSpacing.xl),
    ('xxl', AppSpacing.xxl),
    ('xxxl', AppSpacing.xxxl),
    ('iconGap (fuera de escala)', AppSpacing.iconGap),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (name, value) in _entries)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                SizedBox(
                    width: 180,
                    child: Text('$name · ${value.toInt()}',
                        style: AppTypography.caption)),
                Container(
                    width: value, height: 16, color: AppColors.primary),
              ],
            ),
          ),
      ],
    );
  }
}

class _RadiusScale extends StatelessWidget {
  const _RadiusScale();

  @override
  Widget build(BuildContext context) {
    const entries = <(String, double)>[
      ('xs', AppRadius.xs),
      ('sm', AppRadius.sm),
      ('md', AppRadius.md),
      ('pill', AppRadius.pill),
    ];
    return Wrap(
      spacing: AppSpacing.md,
      children: [
        for (final (name, value) in entries)
          Column(
            children: [
              Container(
                width: 96,
                height: 48,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(value),
                  border: Border.all(color: AppColors.outlineVariant),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              Text(name, style: AppTypography.caption),
            ],
          ),
      ],
    );
  }
}

class _Elevations extends StatelessWidget {
  const _Elevations();

  @override
  Widget build(BuildContext context) {
    const entries = <(String, List<BoxShadow>)>[
      ('level1', AppElevation.level1),
      ('level2', AppElevation.level2),
    ];
    return Wrap(
      spacing: AppSpacing.xl,
      children: [
        for (final (name, shadow) in entries)
          Column(
            children: [
              Container(
                width: 140,
                height: 64,
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: AppRadius.mdBorder,
                  boxShadow: shadow,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(name, style: AppTypography.caption),
            ],
          ),
      ],
    );
  }
}

class _RowHeights extends StatelessWidget {
  const _RowHeights();

  @override
  Widget build(BuildContext context) {
    const entries = <(String, double)>[
      ('tableRowHeight', AppSizing.tableRowHeight),
      ('tableHeaderHeightNoCounts', AppSizing.tableHeaderHeightNoCounts),
      ('tableHeaderHeightWithCounts', AppSizing.tableHeaderHeightWithCounts),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (name, value) in entries)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                SizedBox(
                    width: 260,
                    child: Text('$name · ${value.toInt()}',
                        style: AppTypography.caption)),
                Container(
                  width: 240,
                  height: value,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerHigh,
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _EditableCells extends StatelessWidget {
  const _EditableCells();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Clic en la celda (o Tab + Enter) la convierte en campo: el lápiz '
          'desaparece y se puede escribir. Enter o salir del foco guarda, Escape cancela.',
          style: AppTypography.caption,
        ),
        const SizedBox(height: AppSpacing.md),
        for (final (label, editable) in const [
          ('Editable', true),
          ('Solo lectura', false),
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Row(
              children: [
                SizedBox(
                    width: 140,
                    child: Text(label, style: AppTypography.caption)),
                Container(
                  width: AppSizing.colTelefono + 80,
                  height: AppSizing.tableRowHeight,
                  color: AppColors.rowUnmarked,
                  alignment: Alignment.centerLeft,
                  child: EditableTextCell(
                    value: '0981 234 567',
                    editable: editable,
                    semanticLabel: 'Teléfono',
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StateViews extends StatelessWidget {
  const _StateViews();

  @override
  Widget build(BuildContext context) {
    final views = <(String, Widget)>[
      ('Padrón sin importar', AppStateView.emptyRoll()),
      ('Sector sin gente', AppStateView.emptySector()),
      ('Sin resultados', AppStateView.noResults(onClearFilters: () {})),
      ('Error de carga', AppStateView.error(onRetry: () {})),
      ('Cargando', const AppTableSkeleton(rowCount: 5)),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (label, view) in views)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: AppTypography.tableHeader),
                const SizedBox(height: AppSpacing.sm),
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainer,
                    borderRadius: AppRadius.smBorder,
                    border: Border.all(color: AppColors.outlineVariant),
                  ),
                  child: view,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
