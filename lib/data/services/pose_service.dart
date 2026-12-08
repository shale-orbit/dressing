import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_pose_detection/google_mlkit_pose_detection.dart';

/// 从照片中识别出的身体锚点，坐标已换算到画布空间
class BodyAnchors {
  const BodyAnchors({
    required this.shoulder,
    required this.crotch,
    required this.shoulderWidth,
    required this.hipWidth,
    this.ankle,
  });

  /// 肩线中点
  final Offset shoulder;

  /// 裆点（髋部中点略向下）
  final Offset crotch;

  /// 肩宽（画布像素）
  final double shoulderWidth;

  /// 髋宽（画布像素）
  final double hipWidth;

  /// 脚踝中点，识别不到时为 null
  final Offset? ankle;
}

/// 基于 ML Kit Pose Detection 的自动关键点识别（单张静态照片）
class PoseService {
  PoseService._();

  static final PoseService instance = PoseService._();

  PoseDetector? _detector;

  PoseDetector get _engine => _detector ??= PoseDetector(
        options: PoseDetectorOptions(mode: PoseDetectionMode.single),
      );

  /// 识别失败、缺少肩/髋关键点或置信度不足时返回 null，由调用方退回手动校准
  Future<BodyAnchors?> detectAnchors({
    required String path,
    required Size imageSize,
    required Rect displayRect,
  }) async {
    if (imageSize.width <= 0 || imageSize.height <= 0) return null;

    final List<Pose> poses;
    try {
      poses = await _engine.processImage(InputImage.fromFilePath(path));
    } on Object catch (error) {
      debugPrint('[pose] detect failed: $error');
      return null;
    }
    debugPrint('[pose] poses=${poses.length} size=$imageSize');
    if (poses.isEmpty) return null;

    final landmarks = poses.first.landmarks;
    debugPrint(
      '[pose] os=${landmarks[PoseLandmarkType.leftShoulder]?.likelihood} '
      'ds=${landmarks[PoseLandmarkType.rightShoulder]?.likelihood} '
      'oh=${landmarks[PoseLandmarkType.leftHip]?.likelihood} '
      'dh=${landmarks[PoseLandmarkType.rightHip]?.likelihood}',
    );
    final leftShoulder = landmarks[PoseLandmarkType.leftShoulder];
    final rightShoulder = landmarks[PoseLandmarkType.rightShoulder];
    final leftHip = landmarks[PoseLandmarkType.leftHip];
    final rightHip = landmarks[PoseLandmarkType.rightHip];
    if (leftShoulder == null ||
        rightShoulder == null ||
        leftHip == null ||
        rightHip == null) {
      return null;
    }
    if ([leftShoulder, rightShoulder, leftHip, rightHip]
        .any((landmark) => landmark.likelihood < .5)) {
      return null;
    }
    // 关键点必须落在照片范围内，否则说明坐标系对不上，宁可走手动校准
    final insideImage = [leftShoulder, rightShoulder, leftHip, rightHip].every(
      (landmark) =>
          landmark.x >= 0 &&
          landmark.y >= 0 &&
          landmark.x <= imageSize.width &&
          landmark.y <= imageSize.height,
    );
    if (!insideImage) return null;

    Offset toCanvas(PoseLandmark landmark) {
      final u = landmark.x / imageSize.width;
      final v = landmark.y / imageSize.height;
      return Offset(
        displayRect.left + u * displayRect.width,
        displayRect.top + v * displayRect.height,
      );
    }

    final shoulderLeft = toCanvas(leftShoulder);
    final shoulderRight = toCanvas(rightShoulder);
    final hipLeft = toCanvas(leftHip);
    final hipRight = toCanvas(rightHip);

    final shoulderWidth = (shoulderRight - shoulderLeft).distance;
    final hipWidth = (hipRight - hipLeft).distance;
    if (shoulderWidth < 1 || hipWidth < 1) return null;

    final shoulder = Offset.lerp(shoulderLeft, shoulderRight, .5)!;
    final hip = Offset.lerp(hipLeft, hipRight, .5)!;
    // 髋关节连线略高于裆点，按髋宽的比例下移得到裤裆位置
    final crotch = Offset(hip.dx, hip.dy + hipWidth * .30);

    final leftAnkle = landmarks[PoseLandmarkType.leftAnkle];
    final rightAnkle = landmarks[PoseLandmarkType.rightAnkle];
    Offset? ankle;
    if (leftAnkle != null &&
        rightAnkle != null &&
        leftAnkle.likelihood >= .5 &&
        rightAnkle.likelihood >= .5) {
      ankle = Offset.lerp(toCanvas(leftAnkle), toCanvas(rightAnkle), .5)!;
    }

    return BodyAnchors(
      shoulder: shoulder,
      crotch: crotch,
      shoulderWidth: shoulderWidth,
      hipWidth: hipWidth,
      ankle: ankle,
    );
  }

  Future<void> dispose() async {
    await _detector?.close();
    _detector = null;
  }
}
