import 'package:flutter/material.dart';

import '../../data/models/clothes.dart';
import '../../data/models/enums.dart';
import '../../l10n/app_localizations.dart';

/// 相机穿搭预览页（骨架，实时预览在后续迭代补全）
class CameraPreviewPage extends StatelessWidget {
  const CameraPreviewPage({
    super.key,
    required this.initialItems,
    required this.initialStyle,
  });

  final List<Clothes> initialItems;
  final StyleType initialStyle;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.white,
        title: Text(l10n.previewTitle),
      ),
      body: Center(
        child: Text(
          initialItems.map((e) => e.name).join(' + '),
          style: const TextStyle(color: Colors.white),
        ),
      ),
    );
  }
}
