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
import '../../data/models/enums.dart';
import '../../l10n/app_localizations.dart';
import '../camera/camera_preview_page.dart';

/// 收藏页：按品类筛选已收藏搭配，支持取消收藏与相机预览
class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  ClothesType? _filter;

  /// 由衣物 ID 还原单品（衣物可能已被软删除，仍保留品类信息）
  List<Clothes> _itemsOf(CollectMatch match) {
    final repo = AppScope.of(context).clothes;
    final items = <Clothes>[];
    for (final id in match.itemIds) {
      final item = repo.byId(id);
      if (item != null) items.add(item);
    }
    return items;
  }

  bool _matchesFilter(CollectMatch match) {
    final filter = _filter;
    if (filter == null) return true;
    return _itemsOf(match).any((e) => e.type == filter);
  }

  Future<void> _remove(CollectMatch match) async {
    final l10n = AppLocalizations.of(context);
    final scope = AppScope.of(context);
    await scope.favorites.remove(match);
    await scope.images.deleteCollectFiles(match.itemSnapshot, match.matchImg);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.uncollected)));
  }

  void _preview(CollectMatch match) {
    final items = _itemsOf(match);
    if (items.isEmpty) return;
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => CameraPreviewPage(
          initialItems: items,
          initialStyle: match.styleType,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scope = AppScope.of(context);

    return ValueListenableBuilder<Box<CollectMatch>>(
      valueListenable: scope.favorites.listenable,
      builder: (context, _, _) {
        return ValueListenableBuilder<Box<Clothes>>(
          valueListenable: scope.clothes.listenable,
          builder: (context, _, _) {
            final all = scope.favorites.all;
            final shown = all.where(_matchesFilter).toList();

            return SafeArea(
              bottom: false,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PageHeader(
                    title: l10n.tabFavorites,
                    subtitle: l10n.favoritesCount(shown.length),
                  ),
                  _filterRow(l10n),
                  const SizedBox(height: 4),
                  Expanded(
                    child: all.isEmpty
                        ? EmptyState(
                            icon: Icons.bookmark_border_rounded,
                            title: l10n.favoritesEmptyTitle,
                            description: l10n.favoritesEmptyDesc,
                          )
                        : shown.isEmpty
                            ? EmptyState(
                                icon: Icons.filter_alt_off_rounded,
                                title: l10n.favoritesEmptyTitle,
                                description: l10n.favoritesEmptyDesc,
                              )
                            : ListView.separated(
                                padding:
                                    const EdgeInsets.fromLTRB(20, 10, 20, 28),
                                itemCount: shown.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 16),
                                itemBuilder: (context, index) {
                                  final match = shown[index];
                                  return _FavoriteCard(
                                    key: ValueKey(match.id),
                                    match: match,
                                    onRemove: () => _remove(match),
                                    onPreview: () => _preview(match),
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

  Widget _filterRow(AppLocalizations l10n) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          SelectPill(
            label: l10n.all,
            selected: _filter == null,
            dense: true,
            onTap: () => setState(() => _filter = null),
          ),
          for (final type in ClothesType.values) ...[
            const SizedBox(width: 8),
            SelectPill(
              label: type.label(l10n),
              selected: _filter == type,
              dense: true,
              onTap: () => setState(() => _filter = type),
            ),
          ],
        ],
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  const _FavoriteCard({
    super.key,
    required this.match,
    required this.onRemove,
    required this.onPreview,
  });

  final CollectMatch match;
  final VoidCallback onRemove;
  final VoidCallback onPreview;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final radius = BorderRadius.circular(AppRadii.lg);

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: radius,
        border: Border.all(
          color: colors.brightness == Brightness.light
              ? AppColors.line
              : AppColors.darkLine,
        ),
        boxShadow: softShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(AppRadii.lg),
            ),
            child: SizedBox(
              height: 168,
              width: double.infinity,
              child: _cover(context),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        match.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.accentSoft,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        l10n.scorePoints(match.score.round()),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accentDeep,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  match.matchDesc,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onRemove,
                        icon: const Icon(Icons.bookmark_remove_outlined,
                            size: 18),
                        label: Text(l10n.removeFavorite),
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                          side: BorderSide(
                            color: colors.onSurface.withValues(alpha: .18),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onPreview,
                        icon: const Icon(Icons.camera_alt_rounded, size: 18),
                        label: Text(l10n.previewOutfit),
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                          backgroundColor: colors.onSurface,
                          foregroundColor: colors.surface,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// 优先使用收藏时的卡片截图（上对齐裁切露出拼贴图），否则用快照拼贴
  Widget _cover(BuildContext context) {
    final images = AppScope.of(context).images;
    if (match.matchImg.isNotEmpty) {
      final file = images.matchFile(match.matchImg);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          cacheWidth: 720,
          errorBuilder: (context, error, stack) => _collage(context),
        );
      }
    }
    return _collage(context);
  }

  Widget _collage(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bg = colors.brightness == Brightness.light
        ? const Color(0xFFF1EDE5)
        : const Color(0xFF232427);
    final snapshots = match.itemSnapshot;

    if (snapshots.isEmpty) {
      return ColoredBox(
        color: bg,
        child: const Center(
          child: Icon(Icons.checkroom_rounded, size: 30, color: AppColors.inkFaint),
        ),
      );
    }

    return ColoredBox(
      color: bg,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            right: -18,
            top: -22,
            child: _blob(110, AppColors.accent.withValues(alpha: .10)),
          ),
          if (snapshots.length > 1)
            Positioned(
              right: 20,
              top: 26,
              child: _snapshot(snapshots[1], width: 118, angle: .05),
            ),
          Positioned(
            left: 24,
            top: 34,
            child: _snapshot(snapshots[0], width: 104, angle: -.05),
          ),
          if (snapshots.length > 2)
            Positioned(
              right: 6,
              bottom: 6,
              child: _snapshot(snapshots[2], width: 92, angle: .07),
            ),
        ],
      ),
    );
  }

  Widget _blob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _snapshot(String name, {required double width, required double angle}) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: width,
        height: width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .14),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: SnapshotImage(fileName: name, cacheWidth: 320),
        ),
      ),
    );
  }
}
