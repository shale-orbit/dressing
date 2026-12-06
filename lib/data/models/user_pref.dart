import 'enums.dart';

/// 用户偏好（Hive 表：prefs，单条记录）
class UserPref {
  const UserPref({
    required this.selectedStyles,
    required this.darkMode,
    required this.lastStyle,
    required this.height,
    required this.weight,
    required this.language,
    this.nickname = '',
    this.avatarName = '',
  });

  factory UserPref.defaults() => const UserPref(
        selectedStyles: [],
        darkMode: false,
        lastStyle: allStyleKey,
        height: defaultHeight,
        weight: defaultWeight,
        language: zh,
      );

  static const String boxKey = 'user';
  static const String allStyleKey = 'all';
  static const String zh = 'zh';
  static const String th = 'th';
  static const int defaultHeight = 170;
  static const int defaultWeight = 60;
  static const int minHeight = 140;
  static const int maxHeight = 210;
  static const int minWeight = 35;
  static const int maxWeight = 130;

  /// 偏好风格列表，推荐结果优先按偏好风格排序
  final List<StyleType> selectedStyles;

  final bool darkMode;

  /// 上次使用的风格，'all' 表示全部风格
  final String lastStyle;

  /// 身高（cm），预览页参考人形高度
  final int height;

  /// 体重（kg），参考人形宽窄微调
  final int weight;

  /// 界面语言：zh / th
  final String language;

  /// 自定义昵称，空串表示使用默认名称
  final String nickname;

  /// 头像文件名（保存在 ImageService.avatarsDir），空串表示使用默认图标
  final String avatarName;

  bool get isThai => language == th;

  /// 上次风格对应的枚举，'all' 时返回 null
  StyleType? get lastStyleType {
    if (lastStyle == allStyleKey) return null;
    return StyleType.fromKey(lastStyle);
  }

  UserPref copyWith({
    List<StyleType>? selectedStyles,
    bool? darkMode,
    String? lastStyle,
    int? height,
    int? weight,
    String? language,
    String? nickname,
    String? avatarName,
  }) {
    return UserPref(
      selectedStyles: selectedStyles ?? this.selectedStyles,
      darkMode: darkMode ?? this.darkMode,
      lastStyle: lastStyle ?? this.lastStyle,
      height: height ?? this.height,
      weight: weight ?? this.weight,
      language: language ?? this.language,
      nickname: nickname ?? this.nickname,
      avatarName: avatarName ?? this.avatarName,
    );
  }
}
