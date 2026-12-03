import 'package:flutter/widgets.dart';

import 'data/repositories/clothes_repository.dart';
import 'data/repositories/favorites_repository.dart';
import 'data/repositories/prefs_repository.dart';
import 'data/services/image_service.dart';

/// 全局数据依赖注入（仓库实例在 main 中创建，生命周期与应用一致）
class AppScope extends InheritedWidget {
  const AppScope({
    super.key,
    required this.clothes,
    required this.favorites,
    required this.prefs,
    required this.images,
    required super.child,
  });

  final ClothesRepository clothes;
  final FavoritesRepository favorites;
  final PrefsRepository prefs;
  final ImageService images;

  static AppScope of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 未挂载：请在 main 中包裹 DressingApp');
    return scope!;
  }

  /// 不建立依赖关系的读取，可在 initState 中使用
  static AppScope read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope 未挂载：请在 main 中包裹 DressingApp');
    return scope!;
  }

  @override
  bool updateShouldNotify(AppScope oldWidget) =>
      clothes != oldWidget.clothes ||
      favorites != oldWidget.favorites ||
      prefs != oldWidget.prefs ||
      images != oldWidget.images;
}
