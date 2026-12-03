import '../models/clothes.dart';
import '../models/enums.dart';
import 'color_harmony.dart';
import 'outfit_candidate.dart';

/// 轻量推荐引擎：衣橱组合 + 权重打分，纯 Dart 实现，可离线运行与单元测试。
///
/// 打分权重：风格命中 50%、品类完整度 20%、配色和谐 20%、新鲜度 10%。
class RecommendationEngine {
  const RecommendationEngine();

  static const int defaultLimit = 4;
  static const int minLimit = 3;
  static const int maxLimit = 5;

  /// [style] 为 null 表示「全部风格」：不做风格过滤，按综合得分排序。
  /// [anchor] 为锚点衣物，返回的每套方案都包含它。
  /// [lockedItemId] 为锁定的单品，同样必须包含。
  /// [excludeKeys] 为「换一批」时上一批方案的去重键。
  RecommendationResult recommend({
    required List<Clothes> wardrobe,
    Clothes? anchor,
    StyleType? style,
    List<StyleType> preferredStyles = const [],
    int? lockedItemId,
    Set<String> excludeKeys = const {},
    int limit = defaultLimit,
    DateTime? now,
  }) {
    final active = wardrobe.where((c) => !c.isArchived).toList();
    if (active.isEmpty) {
      return RecommendationResult(
        outfits: const [],
        missingTypes: const [ClothesType.top, ClothesType.pants],
      );
    }

    final hasUpper = active.any((c) => c.type.isUpper);
    final hasBottom = active.any((c) => c.type.isBottom);

    var uppers = active.where((c) => c.type.isUpper).toList();
    var bottoms = active.where((c) => c.type.isBottom).toList();
    var outers = active.where((c) => c.type == ClothesType.coat).toList();

    // 锚点 / 锁定单品限制候选范围
    final pinned = lockedItemId ?? anchor?.id;
    if (pinned != null) {
      final item = active.where((c) => c.id == pinned).firstOrNull;
      if (item != null) {
        if (item.type.isUpper) {
          uppers = [item];
        } else if (item.type.isBottom) {
          bottoms = [item];
        } else {
          outers = [item];
        }
      }
    }

    // 衣橱缺某一品类时，用 null 占位生成降级方案，避免出现空白结果
    final upperChoices = uppers.isEmpty ? <Clothes?>[null] : uppers;
    final bottomChoices = bottoms.isEmpty ? <Clothes?>[null] : bottoms;
    final outerChoices = <Clothes?>[...outers, null];

    // 锚点就是外套时，外套必须保留
    final outerMustExist = pinned != null &&
        outers.isNotEmpty &&
        outers.first.id == pinned;

    final timestamp = now ?? DateTime.now();
    final candidates = <OutfitCandidate>[];
    final seen = <String>{};

    for (final upper in upperChoices) {
      for (final bottom in bottomChoices) {
        if (upper == null && bottom == null) continue;
        for (final outer in outerChoices) {
          if (outerMustExist && outer == null) continue;
          final candidate = _buildCandidate(
            upper: upper,
            bottom: bottom,
            outer: outer,
            style: style,
            preferredStyles: preferredStyles,
            now: timestamp,
          );
          if (candidate == null) continue;
          if (seen.add(candidate.key)) candidates.add(candidate);
        }
      }
    }

    candidates.sort(_compare);

    final fresh = candidates.where((c) => !excludeKeys.contains(c.key));
    var selected = fresh.take(_clampLimit(limit)).toList();
    // 换一批后剩余不足 3 套时，用已展示过的方案补齐，保证页面不空
    if (selected.length < minLimit) {
      final fill = candidates
          .where((c) => !selected.any((s) => s.key == c.key))
          .take(minLimit - selected.length);
      selected = [...selected, ...fill];
    }

    final missing = <ClothesType>[
      if (!hasUpper) ClothesType.top,
      if (!hasBottom) ClothesType.pants,
    ];

    return RecommendationResult(outfits: selected, missingTypes: missing);
  }

  OutfitCandidate? _buildCandidate({
    required Clothes? upper,
    required Clothes? bottom,
    required Clothes? outer,
    required StyleType? style,
    required List<StyleType> preferredStyles,
    required DateTime now,
  }) {
    final items = [?upper, ?bottom, ?outer];
    if (items.isEmpty) return null;

    final styleResult = _styleScore(items, style, preferredStyles);

    return OutfitCandidate(
      upper: upper,
      bottom: bottom,
      outer: outer,
      style: styleResult.style,
      styleScore: styleResult.score,
      categoryScore: _categoryScore(
        hasUpper: upper != null,
        hasBottom: bottom != null,
        hasOuter: outer != null,
      ),
      colorScore: outfitColorScore(items.map((e) => e.color)),
      freshnessScore: _freshnessScore(items, now),
    );
  }

  ({double score, StyleType style}) _styleScore(
    List<Clothes> items,
    StyleType? wanted,
    List<StyleType> preferredStyles,
  ) {
    if (wanted != null) {
      return (score: _hitRatio(items, wanted), style: wanted);
    }
    final pool = preferredStyles.isEmpty ? StyleType.values : preferredStyles;
    var bestStyle = pool.first;
    var best = -1.0;
    for (final candidate in pool) {
      final ratio = _hitRatio(items, candidate);
      if (ratio > best) {
        best = ratio;
        bestStyle = candidate;
      }
    }
    return (score: best < 0 ? 0 : best, style: bestStyle);
  }

  double _hitRatio(List<Clothes> items, StyleType style) {
    final hit = items.where((c) => c.tagList.contains(style)).length;
    return hit / items.length;
  }

  /// 完整度：内搭 + 下装为完整一套，再加外套最完整；缺一件时降级但仍保留方案
  double _categoryScore({
    required bool hasUpper,
    required bool hasBottom,
    required bool hasOuter,
  }) {
    if (hasUpper && hasBottom) return hasOuter ? 1.0 : 0.9;
    if (hasUpper || hasBottom) return hasOuter ? 0.5 : 0.45;
    return 0.2;
  }

  /// 新鲜度：新录入的衣物得分更高，鼓励用户用上新衣
  double _freshnessScore(List<Clothes> items, DateTime now) {
    var total = 0.0;
    for (final item in items) {
      final days = now.difference(item.createdTime).inDays;
      if (days <= 7) {
        total += 1.0;
      } else if (days <= 30) {
        total += 0.8;
      } else if (days <= 90) {
        total += 0.6;
      } else if (days <= 180) {
        total += 0.4;
      } else {
        total += 0.2;
      }
    }
    return total / items.length;
  }

  int _compare(OutfitCandidate a, OutfitCandidate b) {
    final byScore = b.totalScore.compareTo(a.totalScore);
    if (byScore != 0) return byScore;
    final byColor = b.colorScore.compareTo(a.colorScore);
    if (byColor != 0) return byColor;
    final byFreshness = b.freshnessScore.compareTo(a.freshnessScore);
    if (byFreshness != 0) return byFreshness;
    return a.key.compareTo(b.key);
  }

  int _clampLimit(int limit) =>
      limit < minLimit ? minLimit : (limit > maxLimit ? maxLimit : limit);
}
