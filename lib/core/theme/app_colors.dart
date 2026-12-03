import 'package:flutter/material.dart';

/// 全局配色：米白底 + 低饱和绿点缀，相机预览页使用深色玻璃拟态。
class AppColors {
  const AppColors._();

  // 浅色（默认）
  static const Color canvas = Color(0xFFF6F4EF);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceAlt = Color(0xFFFBF9F5);
  static const Color ink = Color(0xFF1C1C1A);
  static const Color inkMuted = Color(0xFF7A776F);
  static const Color inkFaint = Color(0xFFA9A59B);
  static const Color line = Color(0xFFE7E3DA);

  // 强调色
  static const Color accent = Color(0xFF0FDC78);
  static const Color accentDeep = Color(0xFF0A9E56);
  static const Color accentInk = Color(0xFF04291A);
  static const Color accentSoft = Color(0xFFE4FBF0);

  // 深色（相机预览页 / 深色模式）
  static const Color darkCanvas = Color(0xFF0F0F11);
  static const Color darkSurface = Color(0xFF191A1D);
  static const Color darkSurfaceAlt = Color(0xFF222327);
  static const Color darkInk = Color(0xFFF5F2EC);
  static const Color darkInkMuted = Color(0xFF9C9992);
  static const Color darkLine = Color(0xFF2C2D31);
}
