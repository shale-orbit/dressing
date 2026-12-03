import 'package:dressing/core/theme/app_theme.dart';
import 'package:dressing/data/models/clothes.dart';
import 'package:dressing/data/models/enums.dart';
import 'package:dressing/features/recommend/recommend_page.dart';
import 'package:dressing/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_env.dart';

Clothes build(
  int id,
  String name,
  ClothesType type,
  ColorFamily color,
  List<StyleType> tags,
) {
  return Clothes(
    id: id,
    name: name,
    type: type,
    color: color,
    tagList: tags,
    season: SeasonType.all,
    imgPath: 'img_$id.jpg',
    thumbPath: 'thumb_$id.jpg',
    createdAt: DateTime(2026, 7, 1).millisecondsSinceEpoch,
  );
}

void main() {
  setUpAll(TestEnv.setUp);
  tearDownAll(TestEnv.tearDown);

  testWidgets('推荐页展示搭配卡片、得分与换一批', (tester) async {
    final shirt = build(1, '白衬衫', ClothesType.top, ColorFamily.white,
        [StyleType.commute]);
    final pants = build(2, '黑西裤', ClothesType.pants, ColorFamily.black,
        [StyleType.commute]);
    final coat = build(3, '卡其风衣', ClothesType.coat, ColorFamily.beige,
        [StyleType.commute]);
    await tester.runAsync(() async {
      for (final item in [shirt, pants, coat]) {
        await TestEnv.clothes.save(item);
      }
    });

    await tester.pumpWidget(
      TestEnv.wrap(
        MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: RecommendPage(anchor: shirt),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('换一批'), findsOneWidget);
    expect(find.text('全部风格'), findsOneWidget);
    expect(find.textContaining('套装'), findsWidgets);
    expect(find.textContaining('分'), findsWidgets);
    expect(find.text('预览效果'), findsWidgets);
    expect(find.text('收藏'), findsWidgets);
  });
}
