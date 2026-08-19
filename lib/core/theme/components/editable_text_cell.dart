import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_colors.dart';
import '../app_spacing.dart';
import '../app_typography.dart';

/// A table cell that turns into a text field in place.
///
/// Reading mode shows the value plus a pencil. Clicking anywhere in the cell
/// swaps it for an input: the pencil disappears and the caret lands in the text,
/// ready to type. Enter or losing focus commits, Escape cancels.
///
/// The pencil is deliberately not a button of its own — the whole cell is the
/// control. That keeps the click target big and, because the cell itself takes
/// focus, editing is reachable with Tab + Enter without adding a second stop
/// per column to the tab order.
class EditableTextCell extends StatefulWidget {
  final String value;
  final bool editable;
  final ValueChanged<String>? onSubmitted;
  final TextStyle style;
  final String semanticLabel;

  const EditableTextCell({
    super.key,
    required this.value,
    required this.semanticLabel,
    this.editable = false,
    this.onSubmitted,
    this.style = AppTypography.tableCell,
  });

  @override
  State<EditableTextCell> createState() => _EditableTextCellState();
}

class _EditableTextCellState extends State<EditableTextCell> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.value);
  final FocusNode _fieldFocus = FocusNode();
  bool _editing = false;

  @override
  void didUpdateWidget(EditableTextCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_editing && widget.value != oldWidget.value) {
      _controller.text = widget.value;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _fieldFocus.dispose();
    super.dispose();
  }

  void _startEditing() {
    if (!widget.editable) return;
    setState(() => _editing = true);
    _controller.selection =
        TextSelection.collapsed(offset: _controller.text.length);
    _fieldFocus.requestFocus();
  }

  void _commit() {
    if (!_editing) return;
    setState(() => _editing = false);
    if (_controller.text != widget.value) {
      widget.onSubmitted?.call(_controller.text);
    }
  }

  void _cancel() {
    _controller.text = widget.value;
    setState(() => _editing = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_editing) {
      return Shortcuts(
        shortcuts: const {
          SingleActivator(LogicalKeyboardKey.escape): _CancelIntent(),
        },
        child: Actions(
          actions: {
            _CancelIntent: CallbackAction<_CancelIntent>(
              onInvoke: (_) {
                _cancel();
                return null;
              },
            ),
          },
          child: Focus(
            onFocusChange: (hasFocus) {
              if (!hasFocus) _commit();
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
              child: TextField(
                controller: _controller,
                focusNode: _fieldFocus,
                style: widget.style,
                decoration: const InputDecoration(
                  isDense: true,
                  contentPadding:
                      EdgeInsets.symmetric(horizontal: AppSpacing.xs, vertical: 6),
                  border: OutlineInputBorder(borderRadius: AppRadius.xsBorder),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: AppRadius.xsBorder,
                    borderSide: BorderSide(
                      color: AppColors.primary,
                      width: AppSizing.focusRingWidth,
                    ),
                  ),
                ),
                onSubmitted: (_) => _commit(),
              ),
            ),
          ),
        ),
      );
    }

    final content = Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
      child: Row(
        children: [
          Expanded(
            child: Text(
              widget.value,
              style: widget.style,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              softWrap: false,
            ),
          ),
          if (widget.editable) ...[
            const SizedBox(width: AppSpacing.iconGap),
            const Icon(Icons.edit_outlined,
                size: 13, color: AppColors.onSurfaceVariant),
          ],
        ],
      ),
    );

    if (!widget.editable) {
      return Tooltip(message: widget.value, child: content);
    }

    return Semantics(
      label: widget.semanticLabel,
      textField: true,
      value: widget.value,
      child: InkWell(
        onTap: _startEditing,
        focusColor: AppColors.primaryContainer,
        child: Tooltip(message: widget.value, child: content),
      ),
    );
  }
}

class _CancelIntent extends Intent {
  const _CancelIntent();
}
