import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../models/user_pref.dart';

/// 用户偏好仓库，变更时通知界面（语言、深色模式、身高体重等）
class PrefsRepository extends ChangeNotifier {
  PrefsRepository(this._box) {
    _box.listenable().addListener(_onBoxChanged);
  }

  final Box<UserPref> _box;

  UserPref get value => _box.get(UserPref.boxKey) ?? UserPref.defaults();

  Future<void> save(UserPref pref) => _box.put(UserPref.boxKey, pref);

  Future<void> update(UserPref Function(UserPref current) transform) =>
      save(transform(value));

  void _onBoxChanged() => notifyListeners();

  @override
  void dispose() {
    _box.listenable().removeListener(_onBoxChanged);
    super.dispose();
  }
}
