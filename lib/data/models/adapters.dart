import 'package:hive/hive.dart';

import 'clothes.dart';
import 'collect_match.dart';
import 'enums.dart';
import 'user_pref.dart';

/// Hive 类型适配器（手写，避免引入 build_runner 代码生成）
///
/// 字段按固定顺序写入，枚举统一以 name 字符串存储，保证可读与可迁移。
class ClothesAdapter extends TypeAdapter<Clothes> {
  ClothesAdapter();

  @override
  final int typeId = 0;

  @override
  Clothes read(BinaryReader reader) {
    final id = reader.readInt();
    final name = reader.readString();
    final type = ClothesType.fromKey(reader.readString());
    final color = ColorFamily.fromKey(reader.readString());
    final tags = reader.readList().cast<String>();
    final season = SeasonType.fromKey(reader.readString());
    final imgPath = reader.readString();
    final thumbPath = reader.readString();
    final createdAt = reader.readInt();
    final isArchived = reader.readBool();

    return Clothes(
      id: id,
      name: name,
      type: type,
      color: color,
      tagList: tags.map(StyleType.fromKey).toList(),
      season: season,
      imgPath: imgPath,
      thumbPath: thumbPath,
      createdAt: createdAt,
      isArchived: isArchived,
    );
  }

  @override
  void write(BinaryWriter writer, Clothes obj) {
    writer.writeInt(obj.id);
    writer.writeString(obj.name);
    writer.writeString(obj.type.name);
    writer.writeString(obj.color.name);
    writer.writeStringList(obj.tagList.map((e) => e.name).toList());
    writer.writeString(obj.season.name);
    writer.writeString(obj.imgPath);
    writer.writeString(obj.thumbPath);
    writer.writeInt(obj.createdAt);
    writer.writeBool(obj.isArchived);
  }

}

class CollectMatchAdapter extends TypeAdapter<CollectMatch> {
  CollectMatchAdapter();

  @override
  final int typeId = 1;

  @override
  CollectMatch read(BinaryReader reader) {
    final id = reader.readInt();
    final title = reader.readString();
    final itemIds = reader.readList().cast<int>();
    final snapshot = reader.readList().cast<String>();
    final style = StyleType.fromKey(reader.readString());
    final desc = reader.readString();
    final matchImg = reader.readString();
    final score = reader.readDouble();
    final createdAt = reader.readInt();

    return CollectMatch(
      id: id,
      title: title,
      itemIds: itemIds,
      itemSnapshot: snapshot,
      styleType: style,
      matchDesc: desc,
      matchImg: matchImg,
      score: score,
      createdAt: createdAt,
    );
  }

  @override
  void write(BinaryWriter writer, CollectMatch obj) {
    writer.writeInt(obj.id);
    writer.writeString(obj.title);
    writer.writeIntList(obj.itemIds);
    writer.writeStringList(obj.itemSnapshot);
    writer.writeString(obj.styleType.name);
    writer.writeString(obj.matchDesc);
    writer.writeString(obj.matchImg);
    writer.writeDouble(obj.score);
    writer.writeInt(obj.createdAt);
  }

}

class UserPrefAdapter extends TypeAdapter<UserPref> {
  UserPrefAdapter();

  @override
  final int typeId = 2;

  @override
  UserPref read(BinaryReader reader) {
    final styles = reader.readList()
        .cast<String>()
        .map(StyleType.fromKey)
        .toList();
    final darkMode = reader.readBool();
    final lastStyle = reader.readString();
    final height = reader.readInt();
    final weight = reader.readInt();
    final language = reader.readString();
    // 昵称与头像为后加字段：旧数据没有这两个字符串，读取前先看剩余字节
    final nickname = reader.availableBytes >= 4 ? reader.readString() : '';
    final avatarName = reader.availableBytes >= 4 ? reader.readString() : '';

    return UserPref(
      selectedStyles: styles,
      darkMode: darkMode,
      lastStyle: lastStyle,
      height: height,
      weight: weight,
      language: language,
      nickname: nickname,
      avatarName: avatarName,
    );
  }

  @override
  void write(BinaryWriter writer, UserPref obj) {
    writer.writeStringList(obj.selectedStyles.map((e) => e.name).toList());
    writer.writeBool(obj.darkMode);
    writer.writeString(obj.lastStyle);
    writer.writeInt(obj.height);
    writer.writeInt(obj.weight);
    writer.writeString(obj.language);
    writer.writeString(obj.nickname);
    writer.writeString(obj.avatarName);
  }

}
