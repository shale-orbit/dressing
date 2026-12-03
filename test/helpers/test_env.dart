import 'dart:io';

import 'package:dressing/app_scope.dart';
import 'package:dressing/data/repositories/clothes_repository.dart';
import 'package:dressing/data/repositories/favorites_repository.dart';
import 'package:dressing/data/repositories/prefs_repository.dart';
import 'package:dressing/data/services/hive_service.dart';
import 'package:dressing/data/services/image_service.dart';
import 'package:flutter/widgets.dart';

/// 测试环境：初始化临时目录中的 Hive，并构造与 main 一致的依赖树
class TestEnv {
  const TestEnv._();

  static late Directory dir;
  static late ClothesRepository clothes;
  static late FavoritesRepository favorites;
  static late PrefsRepository prefs;
  static late ImageService images;

  static Future<void> setUp() async {
    dir = await Directory.systemTemp.createTemp('dressing_test_');
    await HiveService.init(path: dir.path);
    clothes = ClothesRepository(HiveService.clothes);
    favorites = FavoritesRepository(HiveService.collects);
    prefs = PrefsRepository(HiveService.prefs);
    images = ImageService.forRoot(Directory('${dir.path}/images_root'));
  }

  static Future<void> tearDown() async {
    await HiveService.clothes.clear();
    await HiveService.collects.clear();
    await HiveService.prefs.clear();
  }

  static Widget wrap(Widget child) => AppScope(
        clothes: clothes,
        favorites: favorites,
        prefs: prefs,
        images: images,
        child: child,
      );
}
