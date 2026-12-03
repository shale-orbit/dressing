import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../app_scope.dart';
import '../../core/i18n/enum_labels.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/clothes_image.dart';
import '../../core/widgets/common.dart';
import '../../data/models/clothes.dart';
import '../../data/models/collect_match.dart';
import '../../l10n/app_localizations.dart';
import '../recommend/recommend_page.dart';

/// 首页：快捷入口 + 衣橱概览
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onOpenTab});

  /// 切换底部 Tab：0 首页 / 1 衣橱 / 2 收藏 / 3 我的
  final ValueChanged<int> onOpenTab;

  void _openRecommend(BuildContext context, List<Clothes> wardrobe) {
    if (wardrobe.isEmpty) {
      onOpenTab(1);
      return;
    }
    Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => RecommendPage(anchor: wardrobe.first)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scope = AppScope.of(context);

    return ValueListenableBuilder<Box<Clothes>>(
      valueListenable: scope.clothes.listenable,
      builder: (context, _, _) {
        return ValueListenableBuilder<Box<CollectMatch>>(
          valueListenable: scope.favorites.listenable,
          builder: (context, _, _) {
            final wardrobe = scope.clothes.active;
            return SafeArea(
              bottom: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                children: [
                  PageHeader(
                    title: l10n.homeGreeting,
                    subtitle: l10n.homeSubtitle,
                    padding: EdgeInsets.zero,
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _QuickTile(
                          icon: Icons.checkroom_rounded,
                          label: l10n.quickWardrobe,
                          caption: l10n.clothesCount(wardrobe.length),
                          onTap: () => onOpenTab(1),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickTile(
                          icon: Icons.auto_awesome_rounded,
                          label: l10n.quickRecommend,
                          onTap: () => _openRecommend(context, wardrobe),
                          highlighted: true,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _QuickTile(
                          icon: Icons.bookmark_rounded,
                          label: l10n.quickFavorites,
                          caption: l10n.favoritesCount(scope.favorites.count),
                          onTap: () => onOpenTab(2),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.wardrobeOverview,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      TextButton(
                        onPressed: () => onOpenTab(1),
                        child: Text(l10n.viewAll),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  if (wardrobe.isEmpty)
                    SizedBox(
                      height: 260,
                      child: EmptyState(
                        icon: Icons.checkroom_rounded,
                        title: l10n.wardrobeEmptyTitle,
                        description: l10n.wardrobeEmptyDesc,
                        actionLabel: l10n.addFirstClothes,
                        onAction: () => onOpenTab(1),
                      ),
                    )
                  else
                    SizedBox(
                      height: 176,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: wardrobe.length > 8 ? 8 : wardrobe.length,
                        separatorBuilder: (_, _) => const SizedBox(width: 12),
                        itemBuilder: (context, index) {
                          final item = wardrobe[index];
                          return _ClothesPreview(
                            clothes: item,
                            onTap: () => Navigator.push<void>(
                              context,
                              MaterialPageRoute(
                                builder: (_) => RecommendPage(anchor: item),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}

class _QuickTile extends StatelessWidget {
  const _QuickTile({
    required this.icon,
    required this.label,
    required this.onTap,
    this.caption,
    this.highlighted = false,
  });

  final IconData icon;
  final String label;
  final String? caption;
  final VoidCallback onTap;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isLight = colors.brightness == Brightness.light;
    final bg = highlighted
        ? (isLight ? AppColors.accentSoft : AppColors.accent.withValues(alpha: .16))
        : colors.surface;
    final radius = BorderRadius.circular(AppRadii.lg);

    return Material(
      color: bg,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          height: 118,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: highlighted
                  ? AppColors.accent.withValues(alpha: .55)
                  : (isLight ? AppColors.line : AppColors.darkLine),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                icon,
                size: 24,
                color: highlighted ? AppColors.accentDeep : colors.onSurface,
              ),
              const Spacer(),
              Text(
                label,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w600,
                  height: 1.25,
                ),
              ),
              if (caption != null) ...[
                const SizedBox(height: 3),
                Text(
                  caption!,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ClothesPreview extends StatelessWidget {
  const _ClothesPreview({
    required this.clothes,
    required this.onTap,
  });

  final Clothes clothes;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadii.md);
    final l10n = AppLocalizations.of(context);

    return SizedBox(
      width: 120,
      child: Material(
        color: colors.surface,
        borderRadius: radius,
        child: InkWell(
          onTap: onTap,
          borderRadius: radius,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: radius,
              border: Border.all(
                color: colors.brightness == Brightness.light
                    ? AppColors.line
                    : AppColors.darkLine,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadii.md),
                    ),
                    child: SizedBox.expand(
                      child: ClothesImage(
                        thumbName: clothes.thumbPath,
                        imgName: clothes.imgPath,
                        cacheWidth: 240,
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 8, 10, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        clothes.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        clothes.type.label(l10n),
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
