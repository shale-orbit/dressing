import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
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
import '../../data/recommendation/outfit_candidate.dart';
import '../../data/recommendation/recommendation_engine.dart';
import '../../l10n/app_localizations.dart';
import '../camera/camera_preview_page.dart';

/// 穿搭推荐页：锚点衣物 + 风格选择 + 搭配卡片列表
class RecommendPage extends StatefulWidget {
  const RecommendPage({super.key, required this.anchor});

  final Clothes anchor;

  @override
  State<RecommendPage> createState() => _RecommendPageState();
}

class _RecommendPageState extends State<RecommendPage> {
  static const _engine = RecommendationEngine();

  StyleType? _style;
  int? _lockedId;
  Set<String> _shownKeys = {};

  @override
  void initState() {
    super.initState();
    _style = AppScope.read(context).prefs.value.lastStyleType;
  }

  List<Clothes> get _wardrobe => AppScope.of(context).clothes.active;

  List<StyleType> get _preferred => AppScope.of(context).prefs.value.selectedStyles;

  RecommendationResult _compute({Set<String> exclude = const {}}) {
    return _engine.recommend(
      wardrobe: _wardrobe,
      anchor: widget.anchor,
      style: _style,
      preferredStyles: _preferred,
      lockedItemId: _lockedId,
      excludeKeys: exclude,
    );
  }

  void _selectStyle(StyleType? style) {
    setState(() {
      _style = style;
      _shownKeys = {};
    });
    AppScope.of(context).prefs.update(
      (pref) => pref.copyWith(lastStyle: style?.name ?? 'all'),
    );
  }

  void _toggleLock(int itemId) {
    setState(() {
      _lockedId = _lockedId == itemId ? null : itemId;
      _shownKeys = {};
    });
  }

  void _changeBatch(RecommendationResult current) {
    final nextExcluded = {
      ..._shownKeys,
      ...current.outfits.map((e) => e.key),
    };
    final next = _compute(exclude: nextExcluded);
    setState(() => _shownKeys = nextExcluded);
    if (next.outfits.isNotEmpty &&
        next.outfits.every((o) => nextExcluded.contains(o.key))) {
      _toast(AppLocalizations.of(context).batchExhausted);
      setState(() => _shownKeys = {});
    }
  }

  Future<void> _toggleFavorite(
    OutfitCandidate outfit,
    Uint8List? collage,
  ) async {
    final l10n = AppLocalizations.of(context);
    final scope = AppScope.of(context);
    final existing = scope.favorites.findSameItems(outfit.itemIds);
    if (existing != null) {
      await scope.favorites.remove(existing);
      _toast(l10n.uncollected);
      return;
    }

    final id = DateTime.now().microsecondsSinceEpoch;
    final snapshots = await scope.images.createSnapshots(
      id,
      outfit.items.map((e) => e.imgPath).toList(),
    );
    final matchImg = collage == null
        ? ''
        : await scope.images.savePng(collage, prefix: 'match');
    await scope.favorites.add(
      CollectMatch(
        id: id,
        title: l10n.outfitTitle(outfit.style.label(l10n)),
        itemIds: outfit.itemIds,
        itemSnapshot: snapshots,
        styleType: outfit.style,
        matchDesc: l10n.outfitDesc(
          outfit.items.map((e) => e.name).join(' + '),
        ),
        matchImg: matchImg,
        score: outfit.totalScore.toDouble(),
        createdAt: DateTime.now().millisecondsSinceEpoch,
      ),
    );
    if (!mounted) return;
    _toast(l10n.favoritedToast);
  }

  void _openPreview(OutfitCandidate outfit) {
    Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => CameraPreviewPage(
          initialItems: outfit.items,
          initialStyle: outfit.style,
        ),
      ),
    );
  }

  void _toast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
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
          builder: (context, favoritesBox, _) {
            final result = _compute(exclude: _shownKeys);
            return Scaffold(
              appBar: AppBar(
                title: Text(l10n.recommendTitle),
                actions: [
                  TextButton.icon(
                    onPressed: result.outfits.isEmpty
                        ? null
                        : () => _changeBatch(result),
                    icon: const Icon(Icons.autorenew_rounded, size: 18),
                    label: Text(l10n.changeBatch),
                  ),
                  const SizedBox(width: 8),
                ],
              ),
              body: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _anchorStrip(context),
                  _styleSelector(context),
                  if (result.missingTypes.isNotEmpty)
                    _missingBanner(context, result.missingTypes),
                  Expanded(
                    child: result.outfits.isEmpty
                        ? EmptyState(
                            icon: Icons.checkroom_rounded,
                            title: l10n.noOutfitTitle,
                            description: l10n.noOutfitDesc,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                            itemCount: result.outfits.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 18),
                            itemBuilder: (context, index) {
                              final outfit = result.outfits[index];
                              final collected = scope.favorites
                                  .isCollected(outfit.itemIds);
                              return _OutfitCard(
                                outfit: outfit,
                                anchorId: widget.anchor.id,
                                lockedId: _lockedId,
                                collected: collected,
                                onToggleLock: _toggleLock,
                                onFavorite: (collage) =>
                                    _toggleFavorite(outfit, collage),
                                onPreview: () => _openPreview(outfit),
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

  Widget _anchorStrip(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final anchor = widget.anchor;

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              width: 52,
              height: 52,
              child: ClothesImage(
                thumbName: anchor.thumbPath,
                imgName: anchor.imgPath,
                cacheWidth: 160,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  anchor.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: 4),
                Text(
                  '${anchor.type.label(l10n)} · ${anchor.color.label(l10n)}',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: colors.onSurface.withValues(alpha: .18)),
            ),
            child: Text(
              l10n.anchorTag,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
    );
  }

  Widget _styleSelector(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        children: [
          SelectPill(
            label: l10n.allStyles,
            selected: _style == null,
            dense: true,
            onTap: () => _selectStyle(null),
          ),
          for (final style in StyleType.values) ...[
            const SizedBox(width: 8),
            SelectPill(
              label: style.label(l10n),
              selected: _style == style,
              dense: true,
              onTap: () => _selectStyle(style),
            ),
          ],
        ],
      ),
    );
  }

  Widget _missingBanner(BuildContext context, List<ClothesType> missing) {
    final l10n = AppLocalizations.of(context);
    final names = missing.map((e) => e.label(l10n)).join(' / ');
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 14, 20, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(AppRadii.md),
      ),
      child: Row(
        children: [
          const Icon(Icons.info_outline_rounded,
              size: 18, color: AppColors.accentDeep),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.missingTypeHint(names),
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accentInk,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  l10n.missingTypeHintDesc,
                  style: TextStyle(
                    fontSize: 11,
                    color: AppColors.accentInk.withValues(alpha: .72),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OutfitCard extends StatefulWidget {
  const _OutfitCard({
    required this.outfit,
    required this.anchorId,
    required this.lockedId,
    required this.collected,
    required this.onToggleLock,
    required this.onFavorite,
    required this.onPreview,
  });

  final OutfitCandidate outfit;
  final int anchorId;
  final int? lockedId;
  final bool collected;
  final ValueChanged<int> onToggleLock;
  final Future<void> Function(Uint8List? collage) onFavorite;
  final VoidCallback onPreview;

  @override
  State<_OutfitCard> createState() => _OutfitCardState();
}

class _OutfitCardState extends State<_OutfitCard> {
  final GlobalKey _boundaryKey = GlobalKey();
  bool _busy = false;

  Future<void> _favorite() async {
    if (_busy) return;
    setState(() => _busy = true);
    Uint8List? bytes;
    try {
      final boundary = _boundaryKey.currentContext?.findRenderObject()
          as RenderRepaintBoundary?;
      if (boundary != null) {
        final image = await boundary.toImage(pixelRatio: 2);
        final data = await image.toByteData(format: ui.ImageByteFormat.png);
        bytes = data?.buffer.asUint8List();
      }
    } on Object {
      bytes = null;
    }
    await widget.onFavorite(bytes);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = Theme.of(context).colorScheme;
    final outfit = widget.outfit;
    final radius = BorderRadius.circular(AppRadii.lg);

    return RepaintBoundary(
      key: _boundaryKey,
      child: Container(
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
            _collage(context),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.outfitTitle(outfit.style.label(l10n)),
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
                          l10n.scorePoints(outfit.totalScore),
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
                    l10n.outfitDesc(
                      outfit.items.map((e) => e.name).join(' + '),
                    ),
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final item in outfit.items)
                        _ItemChip(
                          item: item,
                          isAnchor: item.id == widget.anchorId,
                          locked: item.id == widget.lockedId,
                          onTap: () => widget.onToggleLock(item.id),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: _busy ? null : _favorite,
                          icon: Icon(
                            widget.collected
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 18,
                          ),
                          label: Text(
                            widget.collected ? l10n.favorited : l10n.addToFavorites,
                          ),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(46),
                            foregroundColor: widget.collected
                                ? AppColors.accentDeep
                                : colors.onSurface,
                            side: BorderSide(
                              color: widget.collected
                                  ? AppColors.accent
                                  : colors.onSurface.withValues(alpha: .18),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: widget.onPreview,
                          icon: const Icon(Icons.camera_alt_rounded, size: 18),
                          label: Text(l10n.previewOutfit),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size.fromHeight(46),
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
      ),
    );
  }

  Widget _collage(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final outfit = widget.outfit;
    final bg = colors.brightness == Brightness.light
        ? const Color(0xFFF1EDE5)
        : const Color(0xFF232427);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(AppRadii.lg),
      ),
      child: Container(
        height: 216,
        color: bg,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              right: -18,
              top: -22,
              child: _blob(120, AppColors.accent.withValues(alpha: .10)),
            ),
            Positioned(
              left: -30,
              bottom: -34,
              child: _blob(130, colors.onSurface.withValues(alpha: .05)),
            ),
            if (outfit.bottom != null)
              Positioned(
                right: 26,
                top: 30,
                child: _photo(outfit.bottom!, width: 132, angle: .04),
              ),
            if (outfit.upper != null)
              Positioned(
                left: 28,
                top: 40,
                child: _photo(outfit.upper!, width: 116, angle: -.05),
              ),
            if (outfit.outer != null)
              Positioned(
                right: 10,
                bottom: 10,
                child: _photo(outfit.outer!, width: 104, angle: .06),
              ),
          ],
        ),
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

  Widget _photo(Clothes clothes, {required double width, required double angle}) {
    return Transform.rotate(
      angle: angle,
      child: Container(
        width: width,
        height: width,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white, width: 3),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: .14),
              blurRadius: 18,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: ClothesImage(
            thumbName: clothes.thumbPath,
            imgName: clothes.imgPath,
            cacheWidth: 320,
          ),
        ),
      ),
    );
  }
}

class _ItemChip extends StatelessWidget {
  const _ItemChip({
    required this.item,
    required this.isAnchor,
    required this.locked,
    required this.onTap,
  });

  final Clothes item;
  final bool isAnchor;
  final bool locked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: locked
              ? AppColors.accentSoft
              : colors.onSurface.withValues(alpha: .04),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: locked
                ? AppColors.accent
                : colors.onSurface.withValues(alpha: .10),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (locked || isAnchor) ...[
              Icon(
                locked ? Icons.lock_rounded : Icons.anchor_rounded,
                size: 12,
                color: locked ? AppColors.accentDeep : colors.onSurface.withValues(alpha: .55),
              ),
              const SizedBox(width: 4),
            ],
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 110),
              child: Text(
                item.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: locked
                      ? AppColors.accentInk
                      : colors.onSurface.withValues(alpha: .78),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
