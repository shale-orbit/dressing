import '../models/clothes.dart';
import '../models/enums.dart';

/// 一套候选搭配：内搭 + 下装 + 可选外套
class OutfitCandidate {
  OutfitCandidate({
    required this.upper,
    required this.bottom,
    required this.outer,
    required this.style,
    required this.styleScore,
    required this.categoryScore,
    required this.colorScore,
    required this.freshnessScore,
  });

  /// 内搭（上衣/毛衣），衣橱缺该品类时可能为空
  final Clothes? upper;

  /// 下装（裤子/半身裙），衣橱缺该品类时可能为空
  final Clothes? bottom;

  /// 外套为可选项，缺省时按两件套展示
  final Clothes? outer;

  /// 该方案匹配的风格
  final StyleType style;

  /// 风格命中率 0~1
  final double styleScore;
  final double categoryScore;
  final double colorScore;
  final double freshnessScore;

  /// 百分制综合得分
  int get totalScore => (styleScore * 50 +
          categoryScore * 20 +
          colorScore * 20 +
          freshnessScore * 10)
      .round();

  bool get isComplete => upper != null && bottom != null;

  /// 展示与贴图顺序：内搭 → 下装 → 外套
  List<Clothes> get items => [?upper, ?bottom, ?outer];

  List<int> get itemIds => items.map((e) => e.id).toList();

  /// 用于「换一批」去重
  String get key => (itemIds.toList()..sort()).join('-');

  String get scoreBreakdown => '风格 ${(styleScore * 100).round()} · '
      '完整 ${(categoryScore * 100).round()} · '
      '配色 ${(colorScore * 100).round()} · '
      '新鲜 ${(freshnessScore * 100).round()}';
}

/// 推荐结果：搭配列表 + 缺失品类提示
class RecommendationResult {
  const RecommendationResult({
    required this.outfits,
    required this.missingTypes,
  });

  final List<OutfitCandidate> outfits;

  /// 衣橱中缺失的必要品类，用于「还差一件下装」类补齐提示
  final List<ClothesType> missingTypes;

  bool get isEmpty => outfits.isEmpty;

  static const RecommendationResult empty = RecommendationResult(
    outfits: [],
    missingTypes: [],
  );
}
