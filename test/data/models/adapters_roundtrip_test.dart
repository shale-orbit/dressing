import 'dart:io';

import 'package:dressing/data/models/clothes.dart';
import 'package:dressing/data/models/collect_match.dart';
import 'package:dressing/data/models/enums.dart';
import 'package:dressing/data/models/user_pref.dart';
import 'package:dressing/data/services/hive_service.dart';
import 'package:flutter_test/flutter_test.dart';

/// 真·磁盘往返测试：写入后关闭 Hive，再从同一目录冷启动重开，
/// 验证适配器 read/write 使用的是匹配的二进制格式。
///
/// 注意：同会话内 put/get 走 Hive 的内存缓存，不经过磁盘反序列化，
/// 无法暴露 writeStringList 配 readList 这类读写不匹配的 bug —— 必须 close 再 reopen。
void main() {
  Future<Directory> freshDir() =>
      Directory.systemTemp.createTemp('dressing_rt_');

  Future<void> reopenSameDir(String path) async {
    await HiveService.close();
    await HiveService.init(path: path);
  }

  void cleanUp(Directory dir) {
    addTearDown(() async {
      await HiveService.close();
      try {
        await dir.delete(recursive: true);
      } on FileSystemException {
        // Windows 上偶发文件占用，临时目录留给系统清理
      }
    });
  }

  test('Clothes 冷启动磁盘往返：标签列表完整恢复', () async {
    final dir = await freshDir();
    cleanUp(dir);

    await HiveService.init(path: dir.path);
    const origin = Clothes(
      id: 1730000000000000,
      name: '白色衬衫',
      type: ClothesType.top,
      color: ColorFamily.white,
      tagList: [StyleType.commute, StyleType.minimal, StyleType.sweet],
      season: SeasonType.spring,
      imgPath: 'clothes_1.jpg',
      thumbPath: 'clothes_1_thumb.jpg',
      createdAt: 1730000000000,
      isArchived: true,
    );
    await HiveService.clothes.put(origin.id.toString(), origin);

    await reopenSameDir(dir.path);

    final back = HiveService.clothes.get(origin.id.toString());
    expect(back, isNotNull);
    expect(back!.tagList,
        [StyleType.commute, StyleType.minimal, StyleType.sweet]);
    expect(back.name, '白色衬衫');
    expect(back.type, ClothesType.top);
    expect(back.color, ColorFamily.white);
    expect(back.season, SeasonType.spring);
    expect(back.isArchived, isTrue);
  });

  test('CollectMatch 冷启动磁盘往返：int 列表与字符串快照完整恢复',
      () async {
    final dir = await freshDir();
    cleanUp(dir);

    await HiveService.init(path: dir.path);
    const origin = CollectMatch(
      id: 7,
      title: '温柔通勤套装',
      itemIds: [11, 22, 33, 44],
      itemSnapshot: ['a.jpg', 'b.jpg', 'c.jpg', 'd.jpg'],
      styleType: StyleType.commute,
      matchDesc: '白衬衫 + 直筒裤 + 薄大衣',
      matchImg: 'match_7.png',
      score: 86.5,
      createdAt: 1730000001000,
    );
    await HiveService.collects.put(origin.id.toString(), origin);

    await reopenSameDir(dir.path);

    final back = HiveService.collects.get(origin.id.toString());
    expect(back, isNotNull);
    expect(back!.itemIds, [11, 22, 33, 44]);
    expect(back.itemSnapshot, ['a.jpg', 'b.jpg', 'c.jpg', 'd.jpg']);
    expect(back.styleType, StyleType.commute);
    expect(back.score, 86.5);
    expect(back.sameItems([44, 33, 22, 11]), isTrue);
  });

  test('UserPref 冷启动磁盘往返：风格列表与新字段完整恢复', () async {
    final dir = await freshDir();
    cleanUp(dir);

    await HiveService.init(path: dir.path);
    const origin = UserPref(
      selectedStyles: [StyleType.sport, StyleType.business],
      darkMode: true,
      lastStyle: 'sport',
      height: 180,
      weight: 72,
      language: UserPref.th,
      nickname: '小明',
      avatarName: 'av.png',
    );
    await HiveService.prefs.put(UserPref.boxKey, origin);

    await reopenSameDir(dir.path);

    final back = HiveService.prefs.get(UserPref.boxKey);
    expect(back, isNotNull);
    expect(back!.selectedStyles, [StyleType.sport, StyleType.business]);
    expect(back.darkMode, isTrue);
    expect(back.height, 180);
    expect(back.weight, 72);
    expect(back.language, UserPref.th);
    expect(back.nickname, '小明');
    expect(back.avatarName, 'av.png');
  });
}
