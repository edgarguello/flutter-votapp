import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Drag strip on the trailing edge of a header cell.
///
/// It sits inside the header rather than between columns because the table is a
/// grid of cells with no gaps to put it in. Double-tapping resets the column to
/// its designed width, which is the only way back once someone has dragged a
/// column to something unusable.
class ColumnResizeHandle extends StatefulWidget {
  final ValueChanged<double> onDelta;
  final VoidCallback onReset;
  final double height;

  const ColumnResizeHandle({
    super.key,
    required this.onDelta,
    required this.onReset,
    required this.height,
  });

  @override
  State<ColumnResizeHandle> createState() => _ColumnResizeHandleState();
}

class _ColumnResizeHandleState extends State<ColumnResizeHandle> {
  bool _active = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      onEnter: (_) => setState(() => _active = true),
      onExit: (_) => setState(() => _active = false),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onHorizontalDragUpdate: (details) => widget.onDelta(details.delta.dx),
        onDoubleTap: widget.onReset,
        child: SizedBox(
          width: AppSizing.columnResizeHandleWidth,
          height: widget.height,
          child: Center(
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 90),
              width: 2,
              height: widget.height,
              color: _active ? AppColors.primary : AppColors.outlineVariant,
            ),
          ),
        ),
      ),
    );
  }
}
