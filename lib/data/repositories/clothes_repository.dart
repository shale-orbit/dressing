import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/clothes.dart';
import '../models/enums.dart';

/// 衣物数据仓库
class ClothesRepository {
  ClothesRepository(this._box);

  final Box<Clothes> _box;

  ValueListenable<Box<Clothes>> get listenable => _box.listenable();

  /// 未删除的衣物，按创建时间倒序（新录入的在前）
  List<Clothes> get active {
    final list = _box.values.where((c) => !c.isArchived).toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  /// 全部衣物（含软删除记录，收藏页回溯品类时需要）
  List<Clothes> get all => _box.values.toList();

  int get count => _box.values.where((c) => !c.isArchived).length;

  Clothes? byId(int id) => _box.get(id.toString());

  List<Clothes> byType(ClothesType type) =>
      active.where((c) => c.type == type).toList();

  Future<void> save(Clothes clothes) =>
      _box.put(clothes.id.toString(), clothes);

  /// 软删除：保留记录以便收藏页回溯品类，图片文件由上层清理
  Future<void> archive(Clothes clothes) => _box.put(
        clothes.id.toString(),
        clothes.copyWith(isArchived: true),
      );
}
