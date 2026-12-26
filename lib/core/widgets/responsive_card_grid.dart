import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Computes a responsive grid column count based on available width and the
/// user's chosen item size (`'small'`, `'medium'`, or `'large'`).
int computeResponsiveColumns({
  required double availableWidth,
  required String itemCardSize,
}) {
  final targetTileWidth = switch (itemCardSize) {
    'small' => 155.0,
    'large' => 260.0,
    _ => 200.0, // medium
  };
  final raw = (availableWidth / targetTileWidth).floor();
  return math.max(1, math.min(6, raw));
}

/// Lazy row-based responsive grid that lets every card grow naturally in height
/// so text at 160% scale NEVER overflows or clips (unlike fixed `childAspectRatio`
/// grids), while preserving lazy rendering for 2GB–3GB Android phones.
class ResponsiveCardGrid<T> extends StatelessWidget {
  const ResponsiveCardGrid({
    super.key,
    required this.items,
    required this.itemCardSize,
    required this.itemBuilder,
    this.padding = const EdgeInsets.all(12),
    this.spacing = 12,
    this.controller,
  });

  final List<T> items;
  final String itemCardSize;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final EdgeInsetsGeometry padding;
  final double spacing;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final horizontalPad = padding.horizontal;
        final usableWidth = math.max(120.0, constraints.maxWidth - horizontalPad);
        final columns = computeResponsiveColumns(
          availableWidth: usableWidth,
          itemCardSize: itemCardSize,
        );
        final rowCount = (items.length / columns).ceil();

        return ListView.builder(
          controller: controller,
          padding: padding,
          itemCount: rowCount,
          itemBuilder: (context, rowIndex) {
            final startIndex = rowIndex * columns;
            return Padding(
              padding: EdgeInsets.only(
                bottom: rowIndex == rowCount - 1 ? 0 : spacing,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: List.generate(columns, (colIndex) {
                  final itemIndex = startIndex + colIndex;
                  final rightGap = colIndex == columns - 1 ? 0.0 : spacing;
                  if (itemIndex >= items.length) {
                    return Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: rightGap),
                        child: const SizedBox.shrink(),
                      ),
                    );
                  }
                  return Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(right: rightGap),
                      child: itemBuilder(context, items[itemIndex]),
                    ),
                  );
                }),
              ),
            );
          },
        );
      },
    );
  }
}
