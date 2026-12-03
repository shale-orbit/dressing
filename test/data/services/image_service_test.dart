import 'dart:io';

import 'package:dressing/data/services/image_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  late Directory tmp;
  late ImageService service;

  setUp(() async {
    tmp = await Directory.systemTemp.createTemp('dressing_image_');
    service = ImageService.forRoot(Directory('${tmp.path}/root'));
  });

  tearDown(() async {
    try {
      await tmp.delete(recursive: true);
    } on FileSystemException {
      // 忽略 Windows 文件占用
    }
  });

  Future<File> createSource(int width, int height) async {
    final file = File('${tmp.path}/source.png');
    final image = img.Image(width: width, height: height);
    img.fill(image, color: img.ColorRgb8(220, 220, 220));
    await file.writeAsBytes(img.encodePng(image), flush: true);
    return file;
  }

  test('导入图片后生成原图与 480px 缩略图', () async {
    final source = await createSource(1200, 800);
    final imported = await service.importImage(source);

    expect(service.imageFile(imported.imgName).existsSync(), isTrue);
    expect(service.thumbFile(imported.thumbName).existsSync(), isTrue);

    final thumb = img.decodeImage(
      await service.thumbFile(imported.thumbName).readAsBytes(),
    )!;
    expect(thumb.width, 480);
    expect(thumb.height, 320);
  });

  test('清缓存只删除缩略图与截图，原图保留', () async {
    final source = await createSource(600, 600);
    final imported = await service.importImage(source);
    await service.savePng(await service.thumbFile(imported.thumbName).readAsBytes());

    final result = await service.clearCache();

    expect(result.removedFiles, greaterThanOrEqualTo(2));
    expect(service.thumbFile(imported.thumbName).existsSync(), isFalse);
    expect(service.imageFile(imported.imgName).existsSync(), isTrue);
    // 返回的字节数是清理前的缓存体积
    expect(result.freedBytes, greaterThan(0));
  });

  test('收藏快照独立于原图存在', () async {
    final source = await createSource(300, 300);
    final imported = await service.importImage(source);

    final snapshots = await service.createSnapshots(99, [imported.imgName]);
    expect(snapshots, hasLength(1));

    await service.deleteClothesImages(imported.imgName, imported.thumbName);
    expect(service.imageFile(imported.imgName).existsSync(), isFalse);
    expect(service.snapshotDisplayFile(snapshots.first), isNotNull);
  });
}
