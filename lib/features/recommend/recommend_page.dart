import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../data/models/clothes.dart';

/// 穿搭推荐页（骨架，功能在后续迭代补全）
class RecommendPage extends StatelessWidget {
  const RecommendPage({super.key, required this.anchor});

  final Clothes anchor;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.recommendTitle)),
      body: Center(
        child: Text(anchor.name, style: Theme.of(context).textTheme.titleLarge),
      ),
    );
  }
}
