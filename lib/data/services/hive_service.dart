import 'package:hive_flutter/hive_flutter.dart';

import '../models/adapters.dart';
import '../models/clothes.dart';
import '../models/collect_match.dart';
import '../models/user_pref.dart';

/// Hive 初始化与 Box 访问入口
class HiveService {
  const HiveService._();

  static const String clothesBoxName = 'clothes';
  static const String collectsBoxName = 'collects';
  static const String prefsBoxName = 'prefs';

  static bool _initialized = false;

  /// [path] 仅用于测试注入临时目录
  static Future<void> init({String? path}) async {
    if (_initialized) return;
    if (path != null) {
      Hive.init(path);
    } else {
      await Hive.initFlutter();
    }
    registerAdapters();
    await Future.wait([
      Hive.openBox<Clothes>(clothesBoxName),
      Hive.openBox<CollectMatch>(collectsBoxName),
      Hive.openBox<UserPref>(prefsBoxName),
    ]);
    _initialized = true;
  }

  static void registerAdapters() {
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(ClothesAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(CollectMatchAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(UserPrefAdapter());
    }
  }

  static Box<Clothes> get clothes => Hive.box<Clothes>(clothesBoxName);
  static Box<CollectMatch> get collects => Hive.box<CollectMatch>(collectsBoxName);
  static Box<UserPref> get prefs => Hive.box<UserPref>(prefsBoxName);

  static Future<void> close() async {
    await Hive.close();
    _initialized = false;
  }
}
