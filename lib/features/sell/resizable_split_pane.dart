import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';

/// Tablet & desktop split layout placing [sidePanel] on either the left or
/// right edge with a draggable vertical divider handle to resize it smoothly.
class ResizableSplitPane extends StatefulWidget {
  const ResizableSplitPane({
    super.key,
    required this.mainChild,
    required this.sidePanel,
    required this.panelOnLeft,
    required this.panelWidth,
    required this.onWidthCommitted,
    this.minPanelWidth = 280.0,
    this.maxPanelWidth = 560.0,
  });

  final Widget mainChild;
  final Widget sidePanel;
  final bool panelOnLeft;
  final double panelWidth;
  final ValueChanged<double> onWidthCommitted;
  final double minPanelWidth;
  final double maxPanelWidth;

  @override
  State<ResizableSplitPane> createState() => _ResizableSplitPaneState();
}

class _ResizableSplitPaneState extends State<ResizableSplitPane> {
  double? _dragWidth;
  bool _dragging = false;

  @override
  void didUpdateWidget(covariant ResizableSplitPane oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_dragging && oldWidget.panelWidth != widget.panelWidth) {
      _dragWidth = null;
    }
  }

  double _clamp(double width, double totalWidth) {
    final maxAllowed = math.max(
      widget.minPanelWidth,
      math.min(widget.maxPanelWidth, totalWidth * 0.52),
    );
    return width.clamp(widget.minPanelWidth, maxAllowed);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final effectiveWidth = _clamp(
          _dragWidth ?? widget.panelWidth,
          constraints.maxWidth,
        );

        final dragHandle = MouseRegion(
          cursor: SystemMouseCursors.resizeColumn,
          child: GestureDetector(
            key: const ValueKey('sale_panel_drag_handle'),
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (_) {
              setState(() {
                _dragging = true;
                _dragWidth = effectiveWidth;
              });
            },
            onHorizontalDragUpdate: (details) {
              final current = _dragWidth ?? effectiveWidth;
              final delta = widget.panelOnLeft
                  ? details.delta.dx
                  : -details.delta.dx;
              setState(() {
                _dragWidth = _clamp(current + delta, constraints.maxWidth);
              });
            },
            onHorizontalDragEnd: (_) {
              final committed = _clamp(
                _dragWidth ?? effectiveWidth,
                constraints.maxWidth,
              );
              setState(() {
                _dragging = false;
                _dragWidth = committed;
              });
              widget.onWidthCommitted(committed);
            },
            child: Container(
              width: 14,
              color: _dragging ? AppColors.primaryTint : AppColors.background,
              child: Center(
                child: Container(
                  width: 4,
                  height: 44,
                  decoration: BoxDecoration(
                    color: _dragging
                        ? AppColors.primary
                        : AppColors.borderStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
            ),
          ),
        );

        final panelBox = SizedBox(
          key: const ValueKey('sale_side_panel_box'),
          width: effectiveWidth,
          child: widget.sidePanel,
        );

        return Row(
          children: widget.panelOnLeft
              ? [
                  panelBox,
                  const VerticalDivider(width: 1),
                  dragHandle,
                  const VerticalDivider(width: 1),
                  Expanded(child: widget.mainChild),
                ]
              : [
                  Expanded(child: widget.mainChild),
                  const VerticalDivider(width: 1),
                  dragHandle,
                  const VerticalDivider(width: 1),
                  panelBox,
                ],
        );
      },
    );
  }
}
