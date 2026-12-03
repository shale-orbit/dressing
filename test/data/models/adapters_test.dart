import 'dart:io';

import 'package:dressing/data/models/clothes.dart';
import 'package:dressing/data/models/collect_match.dart';
import 'package:dressing/data/models/enums.dart';
import 'package:dressing/data/models/user_pref.dart';
import 'package:dressing/data/services/hive_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory dir;

  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('dressing_hive_');
    await HiveService.init(path: dir.path);
  });

  tearDownAll(() async {
    await HiveService.clothes.clear();
    await HiveService.collects.clear();
    await HiveService.prefs.clear();
    await HiveService.close();
    try {
      await dir.delete(recursive: true);
    } on FileSystemException {
      // Windows 上偶发文件占用，测试临时目录可留给系统清理
    }
  });

  test('Clothes 经 Hive 读写后字段一致', () async {
    const origin = Clothes(
      id: 1730000000000000,
      name: '白色衬衫',
      type: ClothesType.top,
      color: ColorFamily.white,
      tagList: [StyleType.commute, StyleType.minimal],
      season: SeasonType.spring,
      imgPath: 'clothes_1.jpg',
      thumbPath: 'clothes_1_thumb.jpg',
      createdAt: 1730000000000,
    );

    await HiveService.clothes.put(origin.id.toString(), origin);
    final back = HiveService.clothes.get(origin.id.toString())!;

    expect(back.name, '白色衬衫');
    expect(back.type, ClothesType.top);
    expect(back.color, ColorFamily.white);
    expect(back.tagList, [StyleType.commute, StyleType.minimal]);
    expect(back.season, SeasonType.spring);
    expect(back.thumbPath, 'clothes_1_thumb.jpg');
    expect(back.createdAt, origin.createdAt);
    expect(back.isArchived, isFalse);
  });

  test('CollectMatch 保留衣物快照', () async {
    const origin = CollectMatch(
      id: 1,
      title: '温柔通勤套装',
      itemIds: [11, 22, 33],
      itemSnapshot: ['a.jpg', 'b.jpg', 'c.jpg'],
      styleType: StyleType.commute,
      matchDesc: '白衬衫 + 直筒裤 + 薄大衣',
      matchImg: 'match_1.png',
      score: 86.5,
      createdAt: 1730000001000,
    );

    await HiveService.collects.put(origin.id.toString(), origin);
    final back = HiveService.collects.get(origin.id.toString())!;

    expect(back.itemIds, [11, 22, 33]);
    expect(back.itemSnapshot, ['a.jpg', 'b.jpg', 'c.jpg']);
    expect(back.styleType, StyleType.commute);
    expect(back.score, 86.5);
    expect(back.sameItems([33, 22, 11]), isTrue);
  });

  test('UserPref 默认值与更新', () async {
    final defaults = UserPref.defaults();
    await HiveService.prefs.put(UserPref.boxKey, defaults);
    final back = HiveService.prefs.get(UserPref.boxKey)!;

    expect(back.height, UserPref.defaultHeight);
    expect(back.weight, UserPref.defaultWeight);
    expect(back.language, UserPref.zh);
    expect(back.lastStyleType, isNull);

    final updated = back.copyWith(
      darkMode: true,
      language: UserPref.th,
      selectedStyles: [StyleType.sport],
    );
    await HiveService.prefs.put(UserPref.boxKey, updated);
    final reloaded = HiveService.prefs.get(UserPref.boxKey)!;

    expect(reloaded.isThai, isTrue);
    expect(reloaded.selectedStyles, [StyleType.sport]);
    expect(reloaded.darkMode, isTrue);
  });
}
