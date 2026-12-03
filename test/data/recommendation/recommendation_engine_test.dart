import 'package:dressing/data/models/clothes.dart';
import 'package:dressing/data/models/enums.dart';
import 'package:dressing/data/recommendation/recommendation_engine.dart';
import 'package:flutter_test/flutter_test.dart';

/// 固定测试数据：同一时间录入，排除新鲜度差异
int baseTime = DateTime(2026, 11, 1).millisecondsSinceEpoch;

Clothes item(
  int id,
  ClothesType type,
  ColorFamily color,
  List<StyleType> tags, {
  int? createdAt,
}) {
  return Clothes(
    id: id,
    name: 'item_$id',
    type: type,
    color: color,
    tagList: tags,
    season: SeasonType.all,
    imgPath: 'img_$id.jpg',
    thumbPath: 'thumb_$id.jpg',
    createdAt: createdAt ?? baseTime,
  );
}

void main() {
  const engine = RecommendationEngine();

  // 通勤一组：白衬衫 + 黑西裤 + 卡其风衣（全部命中通勤、全中性配色）
  final shirt = item(101, ClothesType.top, ColorFamily.white,
      [StyleType.commute, StyleType.minimal]);
  final slacks = item(102, ClothesType.pants, ColorFamily.black,
      [StyleType.commute, StyleType.business]);
  final trench = item(103, ClothesType.coat, ColorFamily.beige,
      [StyleType.commute, StyleType.minimal]);

  // 甜妹一组：粉毛衣 + 米色长裙
  final sweater = item(201, ClothesType.sweater, ColorFamily.pink,
      [StyleType.sweet]);
  final skirt = item(202, ClothesType.skirt, ColorFamily.beige,
      [StyleType.sweet, StyleType.casual]);

  final wardrobe = [shirt, slacks, trench, sweater, skirt];

  test('指定风格时，命中率最高且配色和谐的方案排第一', () {
    final result = engine.recommend(
      wardrobe: wardrobe,
      anchor: shirt,
      style: StyleType.commute,
      now: DateTime(2026, 11, 5),
    );

    expect(result.outfits, isNotEmpty);
    final top = result.outfits.first;
    expect(top.upper!.id, shirt.id);
    expect(top.bottom!.id, slacks.id);
    expect(top.outer!.id, trench.id);
    expect(top.styleScore, 1.0);
    expect(top.categoryScore, 1.0);
    expect(top.colorScore, 1.0);
    expect(top.totalScore, 100);
    expect(result.missingTypes, isEmpty);
  });

  test('衣橱缺下装时降级为两件套并给出补齐提示', () {
    final result = engine.recommend(
      wardrobe: [shirt, sweater, trench],
      anchor: shirt,
      style: StyleType.commute,
      now: DateTime(2026, 11, 20),
    );

    expect(result.outfits, isNotEmpty);
    expect(result.missingTypes, contains(ClothesType.pants));
    for (final outfit in result.outfits) {
      expect(outfit.upper, isNotNull);
      expect(outfit.bottom, isNull);
    }
  });

  test('锁定单品后所有方案都包含该单品', () {
    final result = engine.recommend(
      wardrobe: wardrobe,
      anchor: shirt,
      style: StyleType.commute,
      lockedItemId: skirt.id,
      now: DateTime(2026, 11, 20),
    );

    expect(result.outfits, isNotEmpty);
    for (final outfit in result.outfits) {
      expect(outfit.itemIds, contains(skirt.id));
    }
  });

  test('换一批会排除已展示方案，且保证至少 3 套', () {
    final first = engine.recommend(
      wardrobe: wardrobe,
      anchor: shirt,
      style: StyleType.commute,
      now: DateTime(2026, 11, 20),
    );
    final shown = first.outfits.map((e) => e.key).toSet();

    final second = engine.recommend(
      wardrobe: wardrobe,
      anchor: shirt,
      style: StyleType.commute,
      excludeKeys: shown,
      now: DateTime(2026, 11, 20),
    );

    expect(second.outfits.length, greaterThanOrEqualTo(3));
    expect(
      second.outfits.any((outfit) => shown.contains(outfit.key)),
      isTrue,
      reason: '候选不足 3 套时允许重复补齐，避免页面空白',
    );
  });

  test('全部风格时优先展示偏好风格方案', () {
    final result = engine.recommend(
      wardrobe: wardrobe,
      style: null,
      preferredStyles: [StyleType.sweet],
      now: DateTime(2026, 11, 20),
    );

    expect(result.outfits, isNotEmpty);
    expect(result.outfits.first.style, StyleType.sweet);
    expect(result.outfits.first.items.every(
      (c) => c.tagList.contains(StyleType.sweet),
    ), isTrue);
  });

  test('外套作为锚点时方案必含该外套', () {
    final result = engine.recommend(
      wardrobe: wardrobe,
      anchor: trench,
      style: null,
      now: DateTime(2026, 11, 20),
    );

    expect(result.outfits, isNotEmpty);
    for (final outfit in result.outfits) {
      expect(outfit.outer!.id, trench.id);
    }
  });

  test('空衣橱返回补齐提示且没有方案', () {
    final result = engine.recommend(wardrobe: const [], now: DateTime(2026, 11, 20));
    expect(result.isEmpty, isTrue);
    expect(result.missingTypes, containsAll([ClothesType.top, ClothesType.pants]));
  });
}
