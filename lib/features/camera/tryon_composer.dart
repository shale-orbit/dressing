import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

/// 服装贴到人像上的四角四边形（左上、右上、右下、左下）
class GarmentQuad {
  const GarmentQuad({
    required this.topLeft,
    required this.topRight,
    required this.bottomRight,
    required this.bottomLeft,
  });

  final Offset topLeft;
  final Offset topRight;
  final Offset bottomRight;
  final Offset bottomLeft;

  /// 双线性插值：u 横向 0→1，v 纵向 0→1
  Offset pointAt(double u, double v) {
    final top = Offset.lerp(topLeft, topRight, u)!;
    final bottom = Offset.lerp(bottomLeft, bottomRight, u)!;
    return Offset.lerp(top, bottom, v)!;
  }

  Path toPath() => Path()
    ..moveTo(topLeft.dx, topLeft.dy)
    ..lineTo(topRight.dx, topRight.dy)
    ..lineTo(bottomRight.dx, bottomRight.dy)
    ..lineTo(bottomLeft.dx, bottomLeft.dy)
    ..close();

  /// 以四边形中心为基准整体缩放，用于调整服装尺寸
  GarmentQuad scaled(double factor) {
    final center = Offset(
      (topLeft.dx + topRight.dx + bottomRight.dx + bottomLeft.dx) / 4,
      (topLeft.dy + topRight.dy + bottomRight.dy + bottomLeft.dy) / 4,
    );
    Offset expand(Offset point) => center + (point - center) * factor;
    return GarmentQuad(
      topLeft: expand(topLeft),
      topRight: expand(topRight),
      bottomRight: expand(bottomRight),
      bottomLeft: expand(bottomLeft),
    );
  }

  Rect get bounds => Rect.fromLTRB(
        [topLeft.dx, topRight.dx, bottomRight.dx, bottomLeft.dx]
            .reduce((a, b) => a < b ? a : b),
        [topLeft.dy, topRight.dy, bottomRight.dy, bottomLeft.dy]
            .reduce((a, b) => a < b ? a : b),
        [topLeft.dx, topRight.dx, bottomRight.dx, bottomLeft.dx]
            .reduce((a, b) => a > b ? a : b),
        [topLeft.dy, topRight.dy, bottomRight.dy, bottomLeft.dy]
            .reduce((a, b) => a > b ? a : b),
      );
}

/// 把 [source] 按 BoxFit.contain 放进 [target] 后得到的绘制区域
Rect containRect(Size source, Size target) {
  if (source.width <= 0 || source.height <= 0) return Offset.zero & target;
  final scale = (target.width / source.width)
      .clamp(0.0, target.height / source.height);
  final width = source.width * scale;
  final height = source.height * scale;
  return Rect.fromLTWH(
    (target.width - width) / 2,
    (target.height - height) / 2,
    width,
    height,
  );
}

/// 服装整体尺寸系数：按关键点推算的比例往往略小于真实衣物轮廓，
/// 统一在这里放大，调大调小只改这一个数
const double kGarmentScale = 1.25;

/// 由「肩线中点」和「裆点」两个锚点推导服装版型。
///
/// 躯干长度决定整体缩放；若提供了肩宽/髋宽（ML Kit 识别结果），
/// 直接用真实比例定宽度，否则按人体比例估算。
class TryOnLayout {
  const TryOnLayout({
    required this.shoulder,
    required this.crotch,
    this.shoulderWidth,
    this.hipWidth,
    this.ankle,
  });

  final Offset shoulder;
  final Offset crotch;
  final double? shoulderWidth;
  final double? hipWidth;
  final Offset? ankle;

  double get torso => (crotch - shoulder).distance;

  double get _centerX => shoulder.dx;

  double get _halfShoulder {
    final width = shoulderWidth;
    if (width != null && width > 0) return width / 2;
    return torso * .36;
  }

  double get _halfHip {
    final width = hipWidth;
    if (width != null && width > 0) return width / 2;
    return torso * .30;
  }

  /// 上衣：领口略高于肩点，下摆盖过裤腰
  GarmentQuad get top {
    final topY = shoulder.dy - torso * .11;
    final bottomY = crotch.dy + torso * .05;
    final topHalf = _halfShoulder * 1.20;
    final bottomHalf = _halfHip * 1.10;
    return GarmentQuad(
      topLeft: Offset(_centerX - topHalf, topY),
      topRight: Offset(_centerX + topHalf, topY),
      bottomRight: Offset(_centerX + bottomHalf, bottomY),
      bottomLeft: Offset(_centerX - bottomHalf, bottomY),
    ).scaled(kGarmentScale);
  }

  /// 下装：腰头藏在衣摆之下，裤脚延伸到脚踝
  GarmentQuad get bottom {
    final topY = crotch.dy - torso * .14;
    final bottomY = ankle?.dy ?? crotch.dy + torso * 1.06;
    final topHalf = _halfHip * 1.16;
    final bottomHalf = _halfHip * 1.00;
    return GarmentQuad(
      topLeft: Offset(_centerX - topHalf, topY),
      topRight: Offset(_centerX + topHalf, topY),
      bottomRight: Offset(_centerX + bottomHalf, bottomY),
      bottomLeft: Offset(_centerX - bottomHalf, bottomY),
    ).scaled(kGarmentScale);
  }
}

/// 试穿合成：人像底图 + 双层服装网格变形 + 接触阴影
class TryOnPainter extends CustomPainter {
  TryOnPainter({
    required this.photo,
    required this.layout,
    required this.brightness,
    required this.garmentOpacity,
    this.topImage,
    this.bottomImage,
    this.showTop = true,
    this.showBottom = true,
    this.showHandles = true,
  });

  final ui.Image photo;
  final TryOnLayout layout;
  final double brightness;
  final double garmentOpacity;
  final ui.Image? topImage;
  final ui.Image? bottomImage;
  final bool showTop;
  final bool showBottom;
  final bool showHandles;

  static const int _cols = 6;
  static const int _rows = 10;

  @override
  void paint(Canvas canvas, Size size) {
    _paintPhoto(canvas, size);

    // 先画下装，再画上衣：上衣下摆压住裤腰，形成穿着层次
    if (showBottom && bottomImage != null) {
      _paintGarment(
        canvas,
        image: bottomImage!,
        quad: layout.bottom,
        shadeAnchors: const [
          (u: .22, v: .55, radius: .30, strength: .18),
          (u: .78, v: .55, radius: .30, strength: .18),
          (u: .50, v: .34, radius: .34, strength: .14),
        ],
      );
    }
    if (showTop && topImage != null) {
      _paintGarment(
        canvas,
        image: topImage!,
        quad: layout.top,
        shadeAnchors: const [
          (u: .12, v: .30, radius: .26, strength: .22),
          (u: .88, v: .30, radius: .26, strength: .22),
          (u: .18, v: .78, radius: .28, strength: .16),
          (u: .82, v: .78, radius: .28, strength: .16),
        ],
      );
    }

    if (showHandles) _paintHandles(canvas);
  }

  void _paintPhoto(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFF101012));
    final fitted = containRect(
      Size(photo.width.toDouble(), photo.height.toDouble()),
      size,
    );
    canvas.drawImageRect(
      photo,
      Rect.fromLTWH(0, 0, photo.width.toDouble(), photo.height.toDouble()),
      fitted,
      Paint()..colorFilter = ui.ColorFilter.matrix(_brightnessMatrix(brightness)),
    );
  }

  /// 网格变形：把服装图按双线性映射铺到四边形上，衣服会随身体收腰
  void _paintGarment(
    Canvas canvas, {
    required ui.Image image,
    required GarmentQuad quad,
    required List<({double u, double v, double radius, double strength})> shadeAnchors,
  }) {
    final positions = Float32List((_rows + 1) * (_cols + 1) * 2);
    final uvs = Float32List(positions.length);
    final indices = Uint16List(_rows * _cols * 6);

    var pointIndex = 0;
    for (var row = 0; row <= _rows; row++) {
      final v = row / _rows;
      for (var col = 0; col <= _cols; col++) {
        final u = col / _cols;
        final point = quad.pointAt(u, v);
        positions[pointIndex] = point.dx;
        positions[pointIndex + 1] = point.dy;
        uvs[pointIndex] = u * image.width;
        uvs[pointIndex + 1] = v * image.height;
        pointIndex += 2;
      }
    }

    var index = 0;
    for (var row = 0; row < _rows; row++) {
      for (var col = 0; col < _cols; col++) {
        final topLeft = row * (_cols + 1) + col;
        indices[index++] = topLeft;
        indices[index++] = topLeft + 1;
        indices[index++] = topLeft + _cols + 1;
        indices[index++] = topLeft + 1;
        indices[index++] = topLeft + _cols + 2;
        indices[index++] = topLeft + _cols + 1;
      }
    }

    final vertices = ui.Vertices.raw(
      ui.VertexMode.triangles,
      positions,
      textureCoordinates: uvs,
      indices: indices,
    );
    final shader = ui.ImageShader(
      image,
      TileMode.clamp,
      TileMode.clamp,
      Matrix4.identity().storage,
    );

    canvas.saveLayer(
      quad.bounds.inflate(24),
      Paint()..color = Colors.white.withValues(alpha: garmentOpacity),
    );
    canvas.drawVertices(
      vertices,
      BlendMode.srcOver,
      Paint()
        ..shader = shader
        ..colorFilter = ui.ColorFilter.matrix(_brightnessMatrix(brightness)),
    );

    // 接触阴影：腋下、腰侧、裤腿内侧的柔和暗部，贴合身体曲面
    canvas.clipPath(quad.toPath());
    for (final anchor in shadeAnchors) {
      final center = quad.pointAt(anchor.u, anchor.v);
      final radius = quad.bounds.height * anchor.radius;
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..shader = ui.Gradient.radial(
            center,
            radius,
            [
              Colors.black.withValues(alpha: anchor.strength),
              Colors.black.withValues(alpha: 0),
            ],
            const [0, 1],
          ),
      );
    }
    canvas.restore();
  }

  void _paintHandles(Canvas canvas) {
    final points = <Offset>[layout.shoulder, layout.crotch];
    final guide = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = Colors.white.withValues(alpha: .55);
    _dashedLine(canvas, layout.shoulder, layout.crotch, guide);

    for (var i = 0; i < points.length; i++) {
      final point = points[i];
      canvas.drawCircle(
        point,
        17,
        Paint()..color = Colors.black.withValues(alpha: .35),
      );
      canvas.drawCircle(
        point,
        17,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..color = Colors.white,
      );
      canvas.drawCircle(point, 5.5, Paint()..color = const Color(0xFF0FDC78));
      final label = TextPainter(
        text: TextSpan(
          text: i == 0 ? '肩' : '裆',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 10,
            fontWeight: FontWeight.w600,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      label.paint(canvas, point + const Offset(-5, 22));
    }
  }

  void _dashedLine(Canvas canvas, Offset from, Offset to, Paint paint) {
    const dash = 7.0;
    const gap = 6.0;
    final delta = to - from;
    final length = delta.distance;
    if (length == 0) return;
    final direction = delta / length;
    var travelled = 0.0;
    while (travelled < length) {
      final end = (travelled + dash).clamp(0.0, length);
      canvas.drawLine(
        from + direction * travelled,
        from + direction * end,
        paint,
      );
      travelled = end + gap;
    }
  }

  static List<double> _brightnessMatrix(double factor) => <double>[
        factor, 0, 0, 0, 0,
        0, factor, 0, 0, 0,
        0, 0, factor, 0, 0,
        0, 0, 0, 1, 0,
      ];

  @override
  bool shouldRepaint(TryOnPainter oldDelegate) =>
      oldDelegate.photo != photo ||
      oldDelegate.topImage != topImage ||
      oldDelegate.bottomImage != bottomImage ||
      oldDelegate.layout.shoulder != layout.shoulder ||
      oldDelegate.layout.crotch != layout.crotch ||
      oldDelegate.brightness != brightness ||
      oldDelegate.garmentOpacity != garmentOpacity ||
      oldDelegate.showTop != showTop ||
      oldDelegate.showBottom != showBottom ||
      oldDelegate.showHandles != showHandles;
}
