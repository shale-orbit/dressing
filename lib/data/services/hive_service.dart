import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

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

    final String baseDir;
    if (path != null) {
      Hive.init(path);
      baseDir = path;
    } else {
      await Hive.initFlutter();
      baseDir = (await getApplicationDocumentsDirectory()).path;
    }
    registerAdapters();

    // 每个 box 独立自愈：单个 box 反序列化失败时备份坏文件并重开空盒，
    // 避免一帧坏数据导致 main() 抛错、首帧永远黑屏。
    await Future.wait([
      _openBoxRecoverable<Clothes>(clothesBoxName, baseDir),
      _openBoxRecoverable<CollectMatch>(collectsBoxName, baseDir),
      _openBoxRecoverable<UserPref>(prefsBoxName, baseDir),
    ]);
    _initialized = true;
  }

  /// 打开 box；失败则把磁盘上的坏文件改名备份，再重开一个空 box。
  static Future<Box<T>> _openBoxRecoverable<T>(String name, String baseDir) async {
    try {
      return await Hive.openBox<T>(name);
    } catch (e, st) {
      debugPrint('Hive openBox($name) 失败，尝试备份后重开：$e\n$st');
      _backupCorruptBox(name, baseDir);
      // 重开空盒；若仍失败则向上抛出，交由上层处理。
      return await Hive.openBox<T>(name);
    }
  }

  /// 把可能损坏的 box 文件（含锁文件）改名为 .corrupt-<时间戳> 备份，保留现场。
  static void _backupCorruptBox(String name, String baseDir) {
    final ts = DateTime.now().millisecondsSinceEpoch;
    for (final suffix in const ['.hive', '.hive.lock', '.lock']) {
      final file = File(p.join(baseDir, '$name$suffix'));
      if (!file.existsSync()) continue;
      try {
        file.renameSync(p.join(baseDir, '$name.corrupt-$ts$suffix'));
      } catch (_) {
        // 改名失败（如被占用）则尝试直接删除，保证能重开。
        try {
          file.deleteSync();
        } catch (_) {}
      }
    }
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
