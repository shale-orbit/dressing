import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/collect_match.dart';

/// 收藏搭配仓库
class FavoritesRepository {
  FavoritesRepository(this._box);

  final Box<CollectMatch> _box;

  ValueListenable<Box<CollectMatch>> get listenable => _box.listenable();

  /// 按收藏时间倒序
  List<CollectMatch> get all {
    final list = _box.values.toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return list;
  }

  int get count => _box.length;

  /// 查找同一套搭配（以衣物 ID 集合判定），用于收藏状态互斥
  CollectMatch? findSameItems(List<int> itemIds) {
    for (final match in _box.values) {
      if (match.sameItems(itemIds)) return match;
    }
    return null;
  }

  bool isCollected(List<int> itemIds) => findSameItems(itemIds) != null;

  Future<void> add(CollectMatch match) =>
      _box.put(match.id.toString(), match);

  Future<void> remove(CollectMatch match) => _box.delete(match.id.toString());
}
