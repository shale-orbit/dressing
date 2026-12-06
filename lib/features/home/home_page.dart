import 'package:flutter/material.dart';

import '../../app_scope.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/clothes.dart';
import '../../l10n/app_localizations.dart';
import '../recommend/recommend_page.dart';

/// 首页：品牌标题卡 + 三个整行入口
class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.onOpenTab});

  /// 切换底部 Tab：0 首页 / 1 衣物库 / 2 收藏夹 / 3 我的
  final ValueChanged<int> onOpenTab;

  void _openRecommend(BuildContext context) {
    final List<Clothes> wardrobe = AppScope.of(context).clothes.active;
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

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
        children: [
          _hero(context, l10n),
          const SizedBox(height: 22),
          _EntryCard(
            icon: Icons.checkroom_rounded,
            title: l10n.quickWardrobe,
            subtitle: l10n.manageClothes,
            onTap: () => onOpenTab(1),
          ),
          const SizedBox(height: 14),
          _EntryCard(
            icon: Icons.auto_awesome_rounded,
            title: l10n.quickRecommend,
            subtitle: l10n.chooseStyle,
            onTap: () => _openRecommend(context),
          ),
          const SizedBox(height: 14),
          _EntryCard(
            icon: Icons.favorite_rounded,
            title: l10n.quickFavorites,
            subtitle: l10n.viewFavorites,
            onTap: () => onOpenTab(2),
          ),
        ],
      ),
    );
  }

  Widget _hero(BuildContext context, AppLocalizations l10n) {
    final colors = Theme.of(context).colorScheme;
    final isLight = colors.brightness == Brightness.light;

    return Container(
      padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadii.xl),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isLight
              ? const [AppColors.accentSoft, AppColors.surface]
              : [AppColors.darkSurfaceAlt, AppColors.darkSurface],
        ),
        border: Border.all(
          color: isLight ? AppColors.line : AppColors.darkLine,
        ),
        boxShadow: softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.appTitle,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontSize: 40,
                  height: 1.12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1.2,
                ),
          ),
          const SizedBox(height: 14),
          // 副标题：文字下方压一条浅色高亮条，呼应手稿的荧光标记效果
          Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: -6,
                right: 52,
                top: 13,
                bottom: 0,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.accent.withValues(
                      alpha: isLight ? .18 : .24,
                    ),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 1),
                child: Text(
                  l10n.homeSubtitle,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 整行入口卡：左侧圆角图标 + 标题副标题 + 右侧箭头
class _EntryCard extends StatelessWidget {
  const _EntryCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isLight = colors.brightness == Brightness.light;
    final radius = BorderRadius.circular(AppRadii.lg);

    return Material(
      color: colors.surface,
      borderRadius: radius,
      child: InkWell(
        onTap: onTap,
        borderRadius: radius,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 16, 16, 16),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(
              color: isLight ? AppColors.line : AppColors.darkLine,
            ),
            boxShadow: softShadow,
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: isLight
                      ? AppColors.accentSoft
                      : AppColors.accent.withValues(alpha: .14),
                  borderRadius: BorderRadius.circular(AppRadii.md),
                  border: Border.all(
                    color: AppColors.accent.withValues(alpha: isLight ? .5 : .3),
                  ),
                ),
                child: Icon(
                  icon,
                  size: 26,
                  color: isLight ? AppColors.accentDeep : AppColors.accent,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right_rounded,
                size: 24,
                color: isLight ? AppColors.inkFaint : AppColors.darkInkMuted,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
