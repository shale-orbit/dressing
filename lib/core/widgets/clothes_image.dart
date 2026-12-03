import 'dart:io';

import 'package:flutter/material.dart';

import '../../app_scope.dart';
import '../theme/app_colors.dart';

/// 统一的衣物图片展示：优先缩略图，缺失时回退原图，加载失败显示占位
class ClothesImage extends StatelessWidget {
  const ClothesImage({
    super.key,
    required this.thumbName,
    required this.imgName,
    this.fit = BoxFit.cover,
    this.cacheWidth = 480,
  });

  /// 直接从快照目录读取（收藏搭配使用）
  final String thumbName;
  final String imgName;
  final BoxFit fit;
  final int cacheWidth;

  @override
  Widget build(BuildContext context) {
    final images = AppScope.of(context).images;
    final File? file = images.displayFile(thumbName, imgName);

    if (file == null) return const _ImagePlaceholder();
    return Image.file(
      file,
      fit: fit,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
      errorBuilder: (context, error, stack) => const _ImagePlaceholder(),
    );
  }
}

/// 读取收藏快照文件
class SnapshotImage extends StatelessWidget {
  const SnapshotImage({
    super.key,
    required this.fileName,
    this.fit = BoxFit.cover,
    this.cacheWidth = 480,
  });

  final String fileName;
  final BoxFit fit;
  final int cacheWidth;

  @override
  Widget build(BuildContext context) {
    final file = AppScope.of(context).images.snapshotDisplayFile(fileName);
    if (file == null) return const _ImagePlaceholder();
    return Image.file(
      file,
      fit: fit,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
      errorBuilder: (context, error, stack) => const _ImagePlaceholder(),
    );
  }
}

class _ImagePlaceholder extends StatelessWidget {
  const _ImagePlaceholder();

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: AppColors.surfaceAlt,
      child: Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          size: 22,
          color: AppColors.inkFaint,
        ),
      ),
    );
  }
}
