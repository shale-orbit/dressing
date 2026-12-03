import 'enums.dart';

/// 收藏搭配（Hive 表：collects）
///
/// 保存衣物图片快照，原衣物被删除后仍可正常展示。
class CollectMatch {
  const CollectMatch({
    required this.id,
    required this.title,
    required this.itemIds,
    required this.itemSnapshot,
    required this.styleType,
    required this.matchDesc,
    required this.matchImg,
    required this.score,
    required this.createdAt,
  });

  final int id;

  /// 搭配标题，例如「温柔通勤套装」
  final String title;

  /// 关联的衣物 ID 列表（一整套）
  final List<int> itemIds;

  /// 衣物图片快照文件名列表，与原衣物解耦
  final List<String> itemSnapshot;

  /// 搭配风格
  final StyleType styleType;

  /// 穿搭文字说明
  final String matchDesc;

  /// 搭配拼版图文件名（收藏时由卡片截图生成，可能为空）
  final String matchImg;

  /// 推荐得分，用于排序
  final double score;

  /// 收藏时间戳
  final int createdAt;

  DateTime get createdTime => DateTime.fromMillisecondsSinceEpoch(createdAt);

  bool sameItems(List<int> other) {
    if (other.length != itemIds.length) return false;
    final a = [...itemIds]..sort();
    final b = [...other]..sort();
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}
