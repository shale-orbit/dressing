/// 品类：上衣 / 裤子 / 半身裙 / 外套 / 毛衣
enum ClothesType {
  top,
  pants,
  skirt,
  coat,
  sweater;

  static ClothesType fromKey(String? key) => values.firstWhere(
        (e) => e.name == key,
        orElse: () => ClothesType.top,
      );

  /// 是否属于"下装"
  bool get isBottom => this == ClothesType.pants || this == ClothesType.skirt;

  /// 是否属于"上装"（不含外套）
  bool get isUpper => this == ClothesType.top || this == ClothesType.sweater;
}

/// 六种内搭风格，另加 UI 层的「全部风格」（不过滤）
enum StyleType {
  casual,
  sweet,
  commute,
  sport,
  minimal,
  business;

  static StyleType fromKey(String? key) => values.firstWhere(
        (e) => e.name == key,
        orElse: () => StyleType.casual,
      );
}

/// 适穿季节
enum SeasonType {
  spring,
  summer,
  autumn,
  winter,
  all;

  static SeasonType fromKey(String? key) => values.firstWhere(
        (e) => e.name == key,
        orElse: () => SeasonType.all,
      );
}

/// 色系冷暖，用于配色和谐度打分
enum ColorTemperature { neutral, warm, cool }

/// 基础色系（衣物录入时选择，参与配色打分）
enum ColorFamily {
  black(ColorTemperature.neutral),
  white(ColorTemperature.neutral),
  gray(ColorTemperature.neutral),
  beige(ColorTemperature.neutral),
  brown(ColorTemperature.warm),
  red(ColorTemperature.warm),
  orange(ColorTemperature.warm),
  yellow(ColorTemperature.warm),
  pink(ColorTemperature.warm),
  green(ColorTemperature.cool),
  blue(ColorTemperature.cool),
  purple(ColorTemperature.cool),
  denim(ColorTemperature.cool);

  const ColorFamily(this.temperature);

  final ColorTemperature temperature;

  static ColorFamily fromKey(String? key) => values.firstWhere(
        (e) => e.name == key,
        orElse: () => ColorFamily.white,
      );

  bool get isNeutral => temperature == ColorTemperature.neutral;
}
