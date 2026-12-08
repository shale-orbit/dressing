import 'dart:io';
import 'dart:isolate';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import '../models/clothes.dart';
import 'image_service.dart';

/// 衣物抠图：把相册/拍照得到的平铺衣物图去掉背景，输出带柔和羽化边缘的透明 PNG，
/// 结果按原图名缓存在 cutouts/ 下，供试穿合成反复使用。
class CutoutService {
  CutoutService(this.images);

  final ImageService images;

  Future<File?> cutoutFor(Clothes clothes) async {
    // 版本前缀：算法改动后旧缓存自动失效，避免继续用坏掉的抠图结果
    final name = 'cut_v4_${clothes.imgPath}.png';
    final cached = images.cutoutFile(name);
    if (cached.existsSync() && cached.lengthSync() > 0) return cached;

    final source = images.imageFile(clothes.imgPath);
    if (!source.existsSync()) return null;

    final bytes = await source.readAsBytes();
    final Uint8List? png;
    try {
      png = await Isolate.run(() => removeBackground(bytes));
    } on Object {
      return null;
    }
    if (png == null) return null;

    await images.cutoutsDir.create(recursive: true);
    await cached.writeAsBytes(png, flush: true);
    return cached;
  }

  /// 纯函数版本，便于 isolate 与测试直接调用
  static Uint8List? removeBackground(Uint8List bytes) {
    var image = img.decodeImage(bytes);
    if (image == null) return null;
    // 相册照片通常只有 RGB 三通道，必须先补上 alpha 通道，否则透明度会被丢弃
    if (image.numChannels != 4) image = image.convert(numChannels: 4);
    if (math.max(image.width, image.height) > 900) {
      image = image.width >= image.height
          ? img.copyResize(image, width: 900)
          : img.copyResize(image, height: 900);
    }

    final w = image.width;
    final h = image.height;
    final total = w * h;

    // 1. 取四边样本色作为背景参考色。
    //    注意：不能拿相邻像素两两比较，否则会顺着柔和渐变一路爬进衣物内部，
    //    把整件浅色衣物吃空、只剩深色描边。
    final references = <img.Pixel>[];
    final seenKeys = <int>{};
    final stride = math.max(1, math.min(w, h) ~/ 80);
    final imageView = image;

    void sample(int x, int y) {
      final pixel = imageView.getPixel(x, y);
      final key = (pixel.r.toInt() >> 3 << 10) |
          (pixel.g.toInt() >> 3 << 5) |
          (pixel.b.toInt() >> 3);
      if (!seenKeys.add(key)) return;
      if (references.length >= 48) return;
      references.add(pixel);
    }

    for (var x = 0; x < w; x += stride) {
      sample(x, 0);
      sample(x, 1);
      sample(x, h - 1);
      sample(x, h - 2);
    }
    for (var y = 0; y < h; y += stride) {
      sample(0, y);
      sample(1, y);
      sample(w - 1, y);
      sample(w - 2, y);
    }

    const tolerance = 42.0;
    final nearBackground = Uint8List(total);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final pixel = image.getPixel(x, y);
        for (final reference in references) {
          if (_distance(pixel, reference) <= tolerance) {
            nearBackground[y * w + x] = 1;
            break;
          }
        }
      }
    }

    // 只删与画布边缘连通的背景，衣物内部的浅色高光不会被误删
    final background = Uint8List(total);
    final queue = <int>[];

    void seed(int x, int y) {
      final index = y * w + x;
      if (background[index] == 1 || nearBackground[index] == 0) return;
      background[index] = 1;
      queue.add(index);
    }

    for (var x = 0; x < w; x++) {
      seed(x, 0);
      seed(x, h - 1);
    }
    for (var y = 1; y < h - 1; y++) {
      seed(0, y);
      seed(w - 1, y);
    }

    var removed = queue.length;
    var cursor = 0;
    while (cursor < queue.length) {
      final index = queue[cursor++];
      final x = index % w;
      final y = index ~/ w;
      for (final offset in const [
        [1, 0],
        [-1, 0],
        [0, 1],
        [0, -1],
      ]) {
        final nx = x + offset[0];
        final ny = y + offset[1];
        if (nx < 0 || ny < 0 || nx >= w || ny >= h) continue;
        final neighbourIndex = ny * w + nx;
        if (background[neighbourIndex] == 1) continue;
        if (nearBackground[neighbourIndex] == 0) continue;
        background[neighbourIndex] = 1;
        removed++;
        queue.add(neighbourIndex);
      }
    }

    // 2. 生成 alpha：背景 0，主体 255；边缘收缩 1px 避免残留描边
    final alpha = Float32List(total);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final index = y * w + x;
        alpha[index] = background[index] == 1 ? 0 : 255;
      }
    }

    final removedRatio = removed / total;
    if (removedRatio < .04 || removedRatio > .90) {
      // 抠图失败：要么几乎没删掉背景，要么把衣物也一并吃空了。
      // 此时退回椭圆软蒙版，保证衣物主体还在、边缘不发硬。
      for (var y = 0; y < h; y++) {
        for (var x = 0; x < w; x++) {
          final dx = (x - w / 2) / (w / 2);
          final dy = (y - h / 2) / (h / 2);
          final distance = math.sqrt(dx * dx + dy * dy);
          final index = y * w + x;
          alpha[index] = 255 * (1 - _smoothStep(.72, 1.02, distance));
        }
      }
    } else {
      // 只保留最大的一块主体，去掉背景里残留的碎点；再补内部的针孔，
      // 最后内缩 2px 去掉与原背景同色的描边，轻微膨胀回来避免细节被吃
      final mask = Uint8List(total);
      for (var index = 0; index < total; index++) {
        mask[index] = background[index] == 1 ? 0 : 1;
      }
      _keepLargestComponent(mask, w, h);
      _fillHoles(mask, w, h);
      for (var index = 0; index < total; index++) {
        alpha[index] = mask[index] == 1 ? 255 : 0;
      }
      _erode(alpha, w, h);
      _erode(alpha, w, h);
      _dilate(alpha, w, h);
    }

    // 3. 羽化：对 alpha 做两次窄半径盒式模糊，边缘柔和但不拖出灰雾
    _blurAlpha(alpha, w, h, 1);
    _blurAlpha(alpha, w, h, 1);

    // 4. 去色污染：半透明边缘像素改用邻近不透明像素的颜色，
    //    否则羽化会把上一层的背景灰一起抹开，形成一圈灰边
    final reds = Uint8List(total);
    final greens = Uint8List(total);
    final blues = Uint8List(total);
    final alphas = Uint8List(total);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final index = y * w + x;
        final pixel = image.getPixel(x, y);
        reds[index] = pixel.r.toInt().clamp(0, 255);
        greens[index] = pixel.g.toInt().clamp(0, 255);
        blues[index] = pixel.b.toInt().clamp(0, 255);
        alphas[index] = alpha[index].round().clamp(0, 255);
      }
    }
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final index = y * w + x;
        final value = alphas[index];
        if (value == 0 || value >= 250) continue;
        var sumR = 0;
        var sumG = 0;
        var sumB = 0;
        var count = 0;
        for (var dy = -3; dy <= 3; dy++) {
          final ny = y + dy;
          if (ny < 0 || ny >= h) continue;
          for (var dx = -3; dx <= 3; dx++) {
            final nx = x + dx;
            if (nx < 0 || nx >= w) continue;
            final neighbour = ny * w + nx;
            if (alphas[neighbour] < 250) continue;
            sumR += reds[neighbour];
            sumG += greens[neighbour];
            sumB += blues[neighbour];
            count++;
          }
        }
        if (count == 0) continue;
        reds[index] = sumR ~/ count;
        greens[index] = sumG ~/ count;
        blues[index] = sumB ~/ count;
      }
    }

    // 5. 写回像素，并按「行/列方向的像素密度」收紧边界：
    //    背景碎边会把 bbox 撑大，导致服装在四边形里显得又窄又短
    var minX = w;
    var minY = h;
    var maxX = -1;
    var maxY = -1;
    final colCounts = Int32List(w);
    final rowCounts = Int32List(h);
    for (var y = 0; y < h; y++) {
      for (var x = 0; x < w; x++) {
        final index = y * w + x;
        final value = alphas[index];
        if (value > 8) {
          if (x < minX) minX = x;
          if (y < minY) minY = y;
          if (x > maxX) maxX = x;
          if (y > maxY) maxY = y;
          colCounts[x]++;
          rowCounts[y]++;
        }
        image.setPixelRgba(
          x,
          y,
          reds[index],
          greens[index],
          blues[index],
          value,
        );
      }
    }
    if (maxX <= minX || maxY <= minY) return null;

    // 用行/列方向的像素密度收掉稀疏的碎边
    var peakCol = 0;
    var peakRow = 0;
    for (var x = 0; x < w; x++) {
      if (colCounts[x] > peakCol) peakCol = colCounts[x];
    }
    for (var y = 0; y < h; y++) {
      if (rowCounts[y] > peakRow) peakRow = rowCounts[y];
    }
    final colLimit = math.max(2, (peakCol * .08).round());
    final rowLimit = math.max(2, (peakRow * .08).round());
    while (minX < maxX && colCounts[minX] < colLimit) {
      minX++;
    }
    while (maxX > minX && colCounts[maxX] < colLimit) {
      maxX--;
    }
    while (minY < maxY && rowCounts[minY] < rowLimit) {
      minY++;
    }
    while (maxY > minY && rowCounts[maxY] < rowLimit) {
      maxY--;
    }

    const padding = 2;
    final left = math.max(0, minX - padding);
    final top = math.max(0, minY - padding);
    final cropped = img.copyCrop(
      image,
      x: left,
      y: top,
      width: math.min(w - left, maxX - minX + 1 + padding * 2),
      height: math.min(h - top, maxY - minY + 1 + padding * 2),
    );
    return Uint8List.fromList(img.encodePng(cropped));
  }

  static double _distance(img.Pixel a, img.Pixel b) {
    final dr = a.r - b.r;
    final dg = a.g - b.g;
    final db = a.b - b.b;
    return math.sqrt(dr * dr + dg * dg + db * db);
  }

  /// 主体边缘内缩 1 像素，去掉与原背景同色的描边
  static void _erode(Float32List alpha, int w, int h) {
    final source = Float32List.fromList(alpha);
    for (var y = 1; y < h - 1; y++) {
      for (var x = 1; x < w - 1; x++) {
        final index = y * w + x;
        if (source[index] == 0) continue;
        final exposed = source[index - 1] == 0 ||
            source[index + 1] == 0 ||
            source[index - w] == 0 ||
            source[index + w] == 0;
        if (exposed) alpha[index] = 90;
      }
    }
  }

  /// 轻微膨胀：把内缩造成的缺口补回来，避免细窄部位被啃断
  static void _dilate(Float32List alpha, int w, int h) {
    final source = Float32List.fromList(alpha);
    for (var y = 1; y < h - 1; y++) {
      for (var x = 1; x < w - 1; x++) {
        final index = y * w + x;
        if (source[index] > 0) continue;
        final touching = source[index - 1] > 0 ||
            source[index + 1] > 0 ||
            source[index - w] > 0 ||
            source[index + w] > 0;
        if (touching) alpha[index] = 90;
      }
    }
  }

  /// 只保留面积最大的前景连通块，去掉背景里残留的小碎点（边缘发花的主因之一）
  static void _keepLargestComponent(Uint8List mask, int w, int h) {
    final labels = Int32List(w * h);
    final queue = <int>[];
    var label = 0;
    var bestLabel = 0;
    var bestSize = 0;

    for (var start = 0; start < mask.length; start++) {
      if (mask[start] == 0 || labels[start] != 0) continue;
      label++;
      queue
        ..clear()
        ..add(start);
      labels[start] = label;
      var head = 0;
      var size = 0;
      while (head < queue.length) {
        final index = queue[head++];
        size++;
        final x = index % w;
        final y = index ~/ w;
        void visit(int nx, int ny) {
          if (nx < 0 || ny < 0 || nx >= w || ny >= h) return;
          final next = ny * w + nx;
          if (mask[next] == 0 || labels[next] != 0) return;
          labels[next] = label;
          queue.add(next);
        }

        visit(x + 1, y);
        visit(x - 1, y);
        visit(x, y + 1);
        visit(x, y - 1);
      }
      if (size > bestSize) {
        bestSize = size;
        bestLabel = label;
      }
    }

    if (bestLabel == 0) return;
    for (var index = 0; index < mask.length; index++) {
      if (mask[index] == 1 && labels[index] != bestLabel) mask[index] = 0;
    }
  }

  /// 补掉前景内部被误删的针孔，避免衣服上出现透明小洞
  static void _fillHoles(Uint8List mask, int w, int h) {
    final reached = Uint8List(w * h);
    final queue = <int>[];

    void seed(int x, int y) {
      final index = y * w + x;
      if (mask[index] == 1 || reached[index] == 1) return;
      reached[index] = 1;
      queue.add(index);
    }

    for (var x = 0; x < w; x++) {
      seed(x, 0);
      seed(x, h - 1);
    }
    for (var y = 1; y < h - 1; y++) {
      seed(0, y);
      seed(w - 1, y);
    }

    var head = 0;
    while (head < queue.length) {
      final index = queue[head++];
      final x = index % w;
      final y = index ~/ w;
      void visit(int nx, int ny) {
        if (nx < 0 || ny < 0 || nx >= w || ny >= h) return;
        final next = ny * w + nx;
        if (mask[next] == 1 || reached[next] == 1) return;
        reached[next] = 1;
        queue.add(next);
      }

      visit(x + 1, y);
      visit(x - 1, y);
      visit(x, y + 1);
      visit(x, y - 1);
    }

    for (var index = 0; index < mask.length; index++) {
      if (mask[index] == 0 && reached[index] == 0) mask[index] = 1;
    }
  }

  /// 可分离盒式模糊，只作用于 alpha 通道
  static void _blurAlpha(Float32List alpha, int w, int h, int radius) {
    final temp = Float32List(alpha.length);
    final span = radius * 2 + 1;
    for (var y = 0; y < h; y++) {
      var sum = 0.0;
      for (var i = -radius; i <= radius; i++) {
        sum += alpha[y * w + i.clamp(0, w - 1)];
      }
      for (var x = 0; x < w; x++) {
        temp[y * w + x] = sum / span;
        sum -= alpha[y * w + (x - radius).clamp(0, w - 1)];
        sum += alpha[y * w + (x + radius + 1).clamp(0, w - 1)];
      }
    }
    for (var x = 0; x < w; x++) {
      var sum = 0.0;
      for (var i = -radius; i <= radius; i++) {
        sum += temp[i.clamp(0, h - 1) * w + x];
      }
      for (var y = 0; y < h; y++) {
        alpha[y * w + x] = sum / span;
        sum -= temp[(y - radius).clamp(0, h - 1) * w + x];
        sum += temp[(y + radius + 1).clamp(0, h - 1) * w + x];
      }
    }
  }

  static double _smoothStep(double edge0, double edge1, double value) {
    final t = ((value - edge0) / (edge1 - edge0)).clamp(0.0, 1.0);
    return t * t * (3 - 2 * t);
  }
}
