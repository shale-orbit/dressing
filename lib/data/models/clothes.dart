import 'enums.dart';

/// 衣物信息（Hive 表：clothes）
class Clothes {
  const Clothes({
    required this.id,
    required this.name,
    required this.type,
    required this.color,
    required this.tagList,
    required this.season,
    required this.imgPath,
    required this.thumbPath,
    required this.createdAt,
    this.isArchived = false,
  });

  /// 衣物唯一标识（时间戳生成，天然有序）
  final int id;
  final String name;

  /// 品类
  final ClothesType type;

  /// 基础色系
  final ColorFamily color;

  /// 适配风格标签（可多选）
  final List<StyleType> tagList;

  /// 适穿季节
  final SeasonType season;

  /// 大图文件名（相对应用私有图片目录）
  final String imgPath;

  /// 缩略图文件名
  final String thumbPath;

  /// 创建时间戳，用于新鲜度排序
  final int createdAt;

  /// 软删除标记
  final bool isArchived;

  DateTime get createdTime => DateTime.fromMillisecondsSinceEpoch(createdAt);

  Clothes copyWith({
    String? name,
    ClothesType? type,
    ColorFamily? color,
    List<StyleType>? tagList,
    SeasonType? season,
    String? imgPath,
    String? thumbPath,
    bool? isArchived,
  }) {
    return Clothes(
      id: id,
      name: name ?? this.name,
      type: type ?? this.type,
      color: color ?? this.color,
      tagList: tagList ?? this.tagList,
      season: season ?? this.season,
      imgPath: imgPath ?? this.imgPath,
      thumbPath: thumbPath ?? this.thumbPath,
      createdAt: createdAt,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  /// 命中指定风格标签的数量
  int styleHitCount(StyleType style) =>
      tagList.where((t) => t == style).length;

  @override
  String toString() =>
      'Clothes(id: $id, name: $name, type: ${type.name}, color: ${color.name})';
}
