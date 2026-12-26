import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../state/app_providers.dart';
import '../constants/category_icons.dart';
import '../theme/app_theme.dart';

/// Displays an item's local compressed photo with memory-conscious decoding
/// (`cacheWidth`) or falls back to a clean category Phosphor icon when the item
/// has no photo.
class ItemPhoto extends ConsumerWidget {
  const ItemPhoto({
    super.key,
    required this.photoPath,
    required this.categoryIconKey,
    this.width,
    this.height,
    this.borderRadius = AppTheme.borderRadius,
    this.iconSize = 36,
    this.cacheWidth = 320,
  });

  final String? photoPath;
  final String categoryIconKey;
  final double? width;
  final double? height;
  final double borderRadius;
  final double iconSize;
  final int cacheWidth;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final storage = ref.watch(photoStorageProvider);
    final File? file = storage.resolveFile(photoPath);
    final hasFile = file != null && file.existsSync();

    return ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: Container(
        width: width,
        height: height,
        color: AppColors.surfaceMuted,
        child: hasFile
            ? Image.file(
                file,
                width: width,
                height: height,
                fit: BoxFit.cover,
                cacheWidth: cacheWidth,
                errorBuilder: (context, error, stackTrace) => _FallbackIcon(
                  iconKey: categoryIconKey,
                  iconSize: iconSize,
                ),
              )
            : _FallbackIcon(
                iconKey: categoryIconKey,
                iconSize: iconSize,
              ),
      ),
    );
  }
}

class _FallbackIcon extends StatelessWidget {
  const _FallbackIcon({
    required this.iconKey,
    required this.iconSize,
  });

  final String iconKey;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Icon(
        CategoryIcons.resolve(iconKey),
        size: iconSize,
        color: AppColors.primary,
      ),
    );
  }
}
