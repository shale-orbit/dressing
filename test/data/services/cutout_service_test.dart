import 'dart:typed_data';

import 'package:dressing/data/services/cutout_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  test('白底衣物图去背景后四角透明、主体不透明', () {
    final source = img.Image(width: 120, height: 120);
    img.fill(source, color: img.ColorRgb8(255, 255, 255));
    img.fillRect(
      source,
      x1: 30,
      y1: 20,
      x2: 90,
      y2: 100,
      color: img.ColorRgb8(200, 40, 40),
    );

    final output = CutoutService.removeBackground(
      Uint8List.fromList(img.encodePng(source)),
    );

    expect(output, isNotNull);
    final decoded = img.decodePng(output!)!;
    expect(decoded.numChannels, 4);

    final center =
        decoded.getPixel(decoded.width ~/ 2, decoded.height ~/ 2);
    expect(center.a, greaterThan(200), reason: '主体应保持不透明');

    final corner = decoded.getPixel(1, 1);
    expect(corner.a, lessThan(40), reason: '背景应被抠成透明并保留羽化');
  });

  test('背景过于杂乱时退回椭圆软蒙版，而不是返回空白图', () {
    final source = img.Image(width: 100, height: 100);
    for (var y = 0; y < 100; y++) {
      for (var x = 0; x < 100; x++) {
        source.setPixelRgba(
          x,
          y,
          (x * 37) % 255,
          (y * 53) % 255,
          ((x + y) * 71) % 255,
          255,
        );
      }
    }

    final output = CutoutService.removeBackground(
      Uint8List.fromList(img.encodePng(source)),
    );

    expect(output, isNotNull);
    final decoded = img.decodePng(output!)!;
    final center =
        decoded.getPixel(decoded.width ~/ 2, decoded.height ~/ 2);
    expect(center.a, greaterThan(120), reason: '中心仍需保留');
  });

  test('深色背景上的浅色衣物不会被泛洪吃空（只剩描边）', () {
    final source = img.Image(width: 150, height: 150);
    img.fill(source, color: img.ColorRgb8(38, 38, 42));
    // 衣物本体带轻微纵向渐变，模拟柔光下的浅色针织
    for (var y = 30; y < 120; y++) {
      for (var x = 40; x < 110; x++) {
        final shade = 200 + ((y - 30) * 40 ~/ 90);
        source.setPixelRgba(x, y, shade, shade, shade + 4, 255);
      }
    }

    final output = CutoutService.removeBackground(
      Uint8List.fromList(img.encodePng(source)),
    );

    expect(output, isNotNull);
    final decoded = img.decodePng(output!)!;
    for (final probe in const [
      [0.5, 0.5],
      [0.3, 0.4],
      [0.7, 0.6],
    ]) {
      final pixel = decoded.getPixel(
        (decoded.width * probe[0]).round().clamp(0, decoded.width - 1),
        (decoded.height * probe[1]).round().clamp(0, decoded.height - 1),
      );
      expect(pixel.a, greaterThan(200), reason: '衣物内部必须保留，不能只剩边缘');
    }
  });
}
