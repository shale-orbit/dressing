import 'dart:io';
import 'dart:isolate';
import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// 衣物图片落地、缩略图生成与文件清理。
///
/// 数据库只存文件名，文件统一放在应用私有目录下：
/// images（原图）/ thumbs（缩略图）/ snapshots（收藏快照）/ matches（拼版图）/
/// shots（预览截图）/ avatars（用户头像）
class ImageService {
  ImageService.forRoot(this.root);

  final Directory root;

  static const int _thumbSize = 480;

  static Future<ImageService> create() async {
    final docs = await getApplicationDocumentsDirectory();
    final service = ImageService.forRoot(
      Directory(p.join(docs.path, 'dressing')),
    );
    await service._ensureDirs();
    return service;
  }

  Directory get imagesDir => Directory(p.join(root.path, 'images'));
  Directory get thumbsDir => Directory(p.join(root.path, 'thumbs'));
  Directory get snapshotsDir => Directory(p.join(root.path, 'snapshots'));
  Directory get matchesDir => Directory(p.join(root.path, 'matches'));
  Directory get shotsDir => Directory(p.join(root.path, 'shots'));
  Directory get avatarsDir => Directory(p.join(root.path, 'avatars'));
  Directory get cutoutsDir => Directory(p.join(root.path, 'cutouts'));

  Future<void> _ensureDirs() async {
    for (final dir in [
      imagesDir,
      thumbsDir,
      snapshotsDir,
      matchesDir,
      shotsDir,
      avatarsDir,
      cutoutsDir,
    ]) {
      await dir.create(recursive: true);
    }
  }

  File imageFile(String name) => File(p.join(imagesDir.path, name));
  File thumbFile(String name) => File(p.join(thumbsDir.path, name));
  File snapshotFile(String name) => File(p.join(snapshotsDir.path, name));
  File matchFile(String name) => File(p.join(matchesDir.path, name));
  File shotFile(String name) => File(p.join(shotsDir.path, name));
  File avatarFile(String name) => File(p.join(avatarsDir.path, name));

  /// 衣物去背景后的透明 PNG，用于试穿合成
  File cutoutFile(String name) => File(p.join(cutoutsDir.path, name));

  /// 读取缩略图，缺失时回退到原图，避免清缓存后出现空白
  File? displayFile(String thumbName, String imgName) {
    final thumb = thumbFile(thumbName);
    if (thumb.existsSync()) return thumb;
    final origin = imageFile(imgName);
    if (origin.existsSync()) return origin;
    return null;
  }

  /// 收藏快照：把原图独立复制一份，防原衣物删除后失效
  File? snapshotDisplayFile(String name) {
    final file = snapshotFile(name);
    return file.existsSync() ? file : null;
  }

  /// 导入图片：复制到私有目录并生成缩略图，返回（原图文件名，缩略图文件名）
  Future<ImportedImage> importImage(File source) async {
    await _ensureDirs();
    final stamp = DateTime.now().microsecondsSinceEpoch;
    final originName = 'clothes_$stamp${_extensionOf(source.path)}';
    final origin = imageFile(originName);
    await source.copy(origin.path);

    final bytes = await origin.readAsBytes();
    Uint8List? thumbBytes;
    try {
      thumbBytes = await Isolate.run(() => _makeThumbnail(bytes));
    } on Object {
      thumbBytes = null;
    }
    final thumbName = 'thumb_$stamp.jpg';
    final thumb = thumbFile(thumbName);
    if (thumbBytes != null) {
      await thumb.writeAsBytes(thumbBytes, flush: true);
    } else {
      // 解码失败时退化为直接复制，保证列表有图可显示
      await origin.copy(thumb.path);
    }
    return ImportedImage(imgName: originName, thumbName: thumbName);
  }

  /// 为收藏搭配生成图片快照，返回快照文件名列表
  Future<List<String>> createSnapshots(
    int matchId,
    List<String> imgNames,
  ) async {
    await _ensureDirs();
    final result = <String>[];
    for (var i = 0; i < imgNames.length; i++) {
      final source = imageFile(imgNames[i]);
      if (!source.existsSync()) continue;
      final name = 'snap_${matchId}_$i${_extensionOf(source.path)}';
      await source.copy(p.join(snapshotsDir.path, name));
      result.add(name);
    }
    return result;
  }

  /// 保存卡片拼版图 / 预览截图（PNG）。
  /// [prefix] 为 match 时保存到 matches，其他保存到 shots。
  Future<String> savePng(Uint8List bytes, {String prefix = 'shot'}) async {
    await _ensureDirs();
    final dir = prefix == 'match' ? matchesDir : shotsDir;
    final name = '${prefix}_${DateTime.now().microsecondsSinceEpoch}.png';
    final file = File(p.join(dir.path, name));
    await file.writeAsBytes(bytes, flush: true);
    return name;
  }

  /// 删除衣物时同步清理原图、缩略图与快照引用
  Future<void> deleteClothesImages(String imgName, String thumbName) async {
    await _tryDelete(imageFile(imgName));
    await _tryDelete(thumbFile(thumbName));
  }

  /// 保存头像：居中裁成方形并压缩到 512px，返回头像文件名
  Future<String> saveAvatar(File source) async {
    await _ensureDirs();
    final name = 'avatar_${DateTime.now().microsecondsSinceEpoch}.jpg';
    final file = avatarFile(name);
    final bytes = await source.readAsBytes();
    Uint8List? avatarBytes;
    try {
      avatarBytes = await Isolate.run(() => _makeAvatar(bytes));
    } on Object {
      avatarBytes = null;
    }
    if (avatarBytes != null) {
      await file.writeAsBytes(avatarBytes, flush: true);
    } else {
      await source.copy(file.path);
    }
    return name;
  }

  /// 更换头像后清理旧文件
  Future<void> deleteAvatar(String name) async {
    if (name.isEmpty) return;
    await _tryDelete(avatarFile(name));
  }

  /// 当前缓存占用字节数（缩略图 + 临时截图）
  Future<int> cacheSize() => _cacheSize();

  /// 取消收藏时清理该搭配的拼版图与快照文件
  Future<void> deleteCollectFiles(List<String> snapshots, String matchImg) async {
    for (final name in snapshots) {
      await _tryDelete(snapshotFile(name));
    }
    if (matchImg.isNotEmpty) await _tryDelete(matchFile(matchImg));
  }

  /// 清理缓存：只删除缩略图与临时截图，不动原图、快照与收藏数据
  Future<CacheClearResult> clearCache() async {
    final freed = await _cacheSize();
    final removedThumbs = await _clearDir(thumbsDir);
    final removedShots = await _clearDir(shotsDir);
    return CacheClearResult(
      removedFiles: removedThumbs + removedShots,
      freedBytes: freed,
    );
  }

  Future<int> _cacheSize() async {
    var total = 0;
    for (final dir in [thumbsDir, shotsDir]) {
      if (!dir.existsSync()) continue;
      await for (final entity in dir.list()) {
        if (entity is File) total += await entity.length();
      }
    }
    return total;
  }

  Future<int> _clearDir(Directory dir) async {
    if (!dir.existsSync()) return 0;
    var count = 0;
    await for (final entity in dir.list()) {
      if (entity is File) {
        await _tryDelete(entity);
        count++;
      }
    }
    return count;
  }

  Future<void> _tryDelete(File file) async {
    try {
      if (await file.exists()) await file.delete();
    } on FileSystemException {
      // 文件可能被占用，忽略
    }
  }

  String _extensionOf(String path) {
    final ext = p.extension(path).toLowerCase();
    if (ext == '.jpg' || ext == '.jpeg' || ext == '.png' || ext == '.webp') {
      return ext;
    }
    return '.jpg';
  }

  static Uint8List? _makeThumbnail(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    final resized = decoded.width >= decoded.height
        ? img.copyResize(decoded, width: _thumbSize)
        : img.copyResize(decoded, height: _thumbSize);
    return Uint8List.fromList(img.encodeJpg(resized, quality: 82));
  }

  /// 头像：居中裁成方形后缩放到 512px，避免原图过大拖慢列表
  static Uint8List? _makeAvatar(Uint8List bytes) {
    final decoded = img.decodeImage(bytes);
    if (decoded == null) return null;
    final side = decoded.width < decoded.height
        ? decoded.width
        : decoded.height;
    final cropped = img.copyCrop(
      decoded,
      x: (decoded.width - side) ~/ 2,
      y: (decoded.height - side) ~/ 2,
      width: side,
      height: side,
    );
    final resized = img.copyResize(cropped, width: 512);
    return Uint8List.fromList(img.encodeJpg(resized, quality: 88));
  }
}

class ImportedImage {
  const ImportedImage({required this.imgName, required this.thumbName});

  final String imgName;
  final String thumbName;
}

class CacheClearResult {
  const CacheClearResult({required this.removedFiles, required this.freedBytes});

  final int removedFiles;
  final int freedBytes;
}
