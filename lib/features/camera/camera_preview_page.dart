import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../app_scope.dart';
import '../../core/i18n/enum_labels.dart';
import '../../core/services/camera_permission_flow.dart';
import '../../core/services/permission_service.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/clothes_image.dart';
import '../../data/models/clothes.dart';
import '../../data/models/enums.dart';
import '../../data/models/user_pref.dart';
import '../../data/recommendation/recommendation_engine.dart';
import '../../l10n/app_localizations.dart';

/// 相机穿搭预览：实时画面 + 三层衣物贴图 + 人形参考线 + 截图保存
class CameraPreviewPage extends StatefulWidget {
  const CameraPreviewPage({
    super.key,
    required this.initialItems,
    required this.initialStyle,
  });

  final List<Clothes> initialItems;
  final StyleType initialStyle;

  @override
  State<CameraPreviewPage> createState() => _CameraPreviewPageState();
}

class _CameraPreviewPageState extends State<CameraPreviewPage>
    with WidgetsBindingObserver {
  static const _engine = RecommendationEngine();

  final GlobalKey _captureKey = GlobalKey();

  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  int _cameraIndex = 0;
  bool _starting = true;
  _CameraError? _error;

  bool _showGuide = true;
  double _opacity = .92;
  StyleType? _style;
  List<_Sticker> _stickers = const [];
  Size _stageSize = Size.zero;
  bool _permissionAsked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _style = widget.initialStyle;
    _stickers = _stickersFrom(widget.initialItems);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_permissionAsked) return;
    _permissionAsked = true;
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    final granted = await ensureCameraPermission(context);
    if (!granted) {
      if (mounted) setState(() => _error = _CameraError.permission);
      return;
    }
    await _startCamera();
  }

  Future<void> _startCamera() async {
    setState(() {
      _starting = true;
      _error = null;
    });
    try {
      final cameras = _cameras.isEmpty ? await availableCameras() : _cameras;
      if (cameras.isEmpty) {
        if (mounted) {
          setState(() {
            _starting = false;
            _error = _CameraError.unavailable;
          });
        }
        return;
      }
      _cameras = cameras;
      _cameraIndex = _cameraIndex.clamp(0, cameras.length - 1);
      final controller = CameraController(
        cameras[_cameraIndex],
        ResolutionPreset.high,
        enableAudio: false,
      );
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _controller = controller;
        _starting = false;
      });
    } on CameraException catch (error) {
      if (!mounted) return;
      setState(() {
        _starting = false;
        _error = error.code.toLowerCase().contains('permission')
            ? _CameraError.permission
            : _CameraError.failed;
      });
    } on Object {
      if (mounted) {
        setState(() {
          _starting = false;
          _error = _CameraError.failed;
        });
      }
    }
  }

  Future<void> _disposeController() async {
    final controller = _controller;
    _controller = null;
    await controller?.dispose();
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2) return;
    await _disposeController();
    _cameraIndex = (_cameraIndex + 1) % _cameras.length;
    await _startCamera();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.inactive) {
      _disposeController();
    } else if (state == AppLifecycleState.resumed && _error == null) {
      _startCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeController();
    super.dispose();
  }

  List<_Sticker> _stickersFrom(List<Clothes> items) {
    final upper = items.where((e) => e.type.isUpper).firstOrNull;
    final bottom = items.where((e) => e.type.isBottom).firstOrNull;
    final outer = items.where((e) => e.type == ClothesType.coat).firstOrNull;
    return [
      if (upper != null)
        _Sticker(
          clothes: upper,
          widthFactor: .46,
          topFactor: .28,
          openFront: false,
        ),
      if (bottom != null)
        _Sticker(
          clothes: bottom,
          widthFactor: .44,
          topFactor: .54,
          openFront: false,
        ),
      if (outer != null)
        _Sticker(
          clothes: outer,
          widthFactor: .52,
          topFactor: .24,
          openFront: true,
        ),
    ];
  }

  /// 页面内切换风格：重新组合一套，贴图随之替换
  void _applyStyle(StyleType? style) {
    final result = _engine.recommend(
      wardrobe: AppScope.of(context).clothes.active,
      style: style,
    );
    if (result.outfits.isEmpty) return;
    setState(() {
      _style = style;
      _stickers = _stickersFrom(result.outfits.first.items);
    });
  }

  Future<void> _capture() async {
    final boundary =
        _captureKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    final l10n = AppLocalizations.of(context);
    final images = AppScope.of(context).images;
    try {
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) return;
      await images.savePng(data.buffer.asUint8List(), prefix: 'shot');
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.capturedToast)));
    } on Object {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.cameraInitFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: AppColors.darkCanvas,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final size = constraints.biggest;
          if (size != _stageSize) {
            _stageSize = size;
            for (final sticker in _stickers) {
              if (!sticker.laidOut) {
                sticker
                  ..offset = Offset(
                    size.width * (.5 - sticker.widthFactor / 2),
                    size.height * sticker.topFactor,
                  )
                  ..laidOut = true;
              }
            }
          }
          return Stack(
            fit: StackFit.expand,
            children: [
              RepaintBoundary(
                key: _captureKey,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _cameraLayer(),
                    const _GridOverlay(),
                    if (_showGuide) _mannequinGuide(),
                    for (final sticker in _stickers) _stickerWidget(sticker),
                  ],
                ),
              ),
              _topBar(context),
              if (_error != null) _errorOverlay(l10n),
              _bottomPanel(context, l10n),
            ],
          );
        },
      ),
    );
  }

  Widget _cameraLayer() {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF3A3A40), Color(0xFF1D1D21), Color(0xFF141417)],
          ),
        ),
        child: _starting
            ? const Center(
                child: SizedBox(
                  width: 26,
                  height: 26,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppColors.accent,
                  ),
                ),
              )
            : const SizedBox.shrink(),
      );
    }

    final previewSize = controller.value.previewSize;
    if (previewSize == null) return const SizedBox.shrink();

    return ClipRect(
      child: FittedBox(
        fit: BoxFit.cover,
        child: SizedBox(
          width: previewSize.height,
          height: previewSize.width,
          child: CameraPreview(controller),
        ),
      ),
    );
  }

  Widget _topBar(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        child: Row(
          children: [
            _GlassButton(
              icon: Icons.arrow_back_rounded,
              onTap: () => Navigator.pop(context),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Center(
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: .38),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: .14),
                    ),
                  ),
                  child: Text(
                    l10n.previewTitle,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.darkInk,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            _GlassButton(
              icon: _showGuide
                  ? Icons.accessibility_new_rounded
                  : Icons.accessibility_new_outlined,
              tooltip: _showGuide ? l10n.hideReference : l10n.showReference,
              active: _showGuide,
              onTap: () => setState(() => _showGuide = !_showGuide),
            ),
            const SizedBox(width: 10),
            _GlassButton(
              icon: Icons.cameraswitch_rounded,
              tooltip: l10n.flipCamera,
              onTap: _flipCamera,
            ),
          ],
        ),
      ),
    );
  }

  Widget _mannequinGuide() {
    final pref = AppScope.of(context).prefs.value;
    final heightRatio = pref.height / UserPref.defaultHeight;
    final weightRatio =
        (pref.weight / UserPref.defaultWeight).clamp(.85, 1.18).toDouble();
    final guideHeight = (_stageSize.height * .52 * heightRatio)
        .clamp(_stageSize.height * .34, _stageSize.height * .66)
        .toDouble();
    final guideWidth = guideHeight * .38 * weightRatio;

    return Positioned(
      left: (_stageSize.width - guideWidth) / 2,
      bottom: 228,
      child: IgnorePointer(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: guideWidth,
              height: guideHeight,
              child: CustomPaint(
                painter: _MannequinPainter(
                  color: Colors.white.withValues(alpha: .42),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: .28),
                borderRadius: BorderRadius.circular(999),
              ),
              child: Text(
                '${pref.height}cm · ${pref.weight}kg',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: .3,
                  color: Colors.white.withValues(alpha: .58),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stickerWidget(_Sticker sticker) {
    final width = _stageSize.width * sticker.widthFactor;
    return Positioned(
      left: sticker.offset.dx,
      top: sticker.offset.dy,
      child: GestureDetector(
        onScaleStart: (_) => sticker.startScale = sticker.scale,
        onScaleUpdate: (details) => setState(() {
          sticker.offset += details.focalPointDelta;
          sticker.scale =
              (sticker.startScale * details.scale).clamp(.55, 2.4).toDouble();
        }),
        child: Opacity(
          opacity: _opacity,
          child: Transform.scale(
            scale: sticker.scale,
            child: SizedBox(
              width: width,
              height: width,
              child: sticker.openFront
                  ? Container(
                      decoration: BoxDecoration(
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: .45),
                            blurRadius: 26,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: ClipPath(
                        clipper: _OpenFrontClipper(),
                        child: _stickerImage(sticker, fit: BoxFit.cover),
                      ),
                    )
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(14),
                      child: _stickerImage(sticker, fit: BoxFit.cover),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _stickerImage(_Sticker sticker, {required BoxFit fit}) {
    return ClothesImage(
      thumbName: sticker.clothes.thumbPath,
      imgName: sticker.clothes.imgPath,
      fit: fit,
      cacheWidth: 640,
    );
  }

  Widget _errorOverlay(AppLocalizations l10n) {
    final isPermission = _error == _CameraError.permission;
    return Container(
      color: Colors.black.withValues(alpha: .72),
      alignment: Alignment.center,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isPermission ? Icons.no_photography_rounded : Icons.videocam_off_rounded,
              color: Colors.white70,
              size: 34,
            ),
            const SizedBox(height: 14),
            Text(
              isPermission ? l10n.camPermPermanentlyDenied : l10n.cameraUnavailable,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
            const SizedBox(height: 18),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                OutlinedButton(
                  onPressed: () {
                    if (isPermission) {
                      PermissionService.openSettings();
                    } else {
                      _startCamera();
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.white,
                    side: const BorderSide(color: Colors.white24),
                    minimumSize: const Size(120, 42),
                  ),
                  child: Text(isPermission ? l10n.goSettings : l10n.retry),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _bottomPanel(BuildContext context, AppLocalizations l10n) {
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          20,
          18,
          20,
          18 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF0C0C0E).withValues(alpha: 0),
              const Color(0xFF0C0C0E).withValues(alpha: .78),
              const Color(0xFF0C0C0E).withValues(alpha: .96),
            ],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              height: 38,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  _styleChip(l10n.allStyles, null),
                  for (final style in StyleType.values) ...[
                    const SizedBox(width: 8),
                    _styleChip(style.label(l10n), style),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Icon(Icons.opacity_rounded,
                    size: 16, color: Colors.white54),
                Expanded(
                  child: Slider(
                    value: _opacity,
                    min: .3,
                    max: 1,
                    onChanged: (value) => setState(() => _opacity = value),
                  ),
                ),
                Text(
                  '${(_opacity * 100).round()}%',
                  style: const TextStyle(fontSize: 11, color: Colors.white54),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.dragHint,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.white.withValues(alpha: .42),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: _capture,
                  child: Container(
                    width: 68,
                    height: 68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 3),
                    ),
                    alignment: Alignment.center,
                    child: Container(
                      width: 54,
                      height: 54,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerRight,
                    child: Icon(
                      Icons.photo_camera_outlined,
                      size: 20,
                      color: Colors.white.withValues(alpha: .28),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _styleChip(String label, StyleType? style) {
    final selected = _style == style;
    return GestureDetector(
      onTap: () => _applyStyle(style),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.accent.withValues(alpha: .18)
              : Colors.white.withValues(alpha: .06),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected
                ? AppColors.accent
                : Colors.white.withValues(alpha: .14),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: selected ? AppColors.accent : Colors.white70,
          ),
        ),
      ),
    );
  }
}

enum _CameraError { permission, unavailable, failed }

class _Sticker {
  _Sticker({
    required this.clothes,
    required this.widthFactor,
    required this.topFactor,
    required this.openFront,
  });

  final Clothes clothes;
  final double widthFactor;
  final double topFactor;

  /// 外套敞开前襟裁剪，露出内搭
  final bool openFront;

  Offset offset = Offset.zero;
  double scale = 1;
  double startScale = 1;
  bool laidOut = false;
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.active = false,
  });

  final IconData icon;
  final VoidCallback onTap;
  final String? tooltip;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final button = GestureDetector(
      onTap: onTap,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: active
              ? AppColors.accent.withValues(alpha: .18)
              : Colors.black.withValues(alpha: .36),
          shape: BoxShape.circle,
          border: Border.all(
            color: active
                ? AppColors.accent
                : Colors.white.withValues(alpha: .16),
          ),
        ),
        child: Icon(
          icon,
          size: 18,
          color: active ? AppColors.accent : AppColors.darkInk,
        ),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}

class _GridOverlay extends StatelessWidget {
  const _GridOverlay();

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: CustomPaint(painter: _GridPainter(), size: Size.infinite),
    );
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withValues(alpha: .06)
      ..strokeWidth = 1;
    for (var i = 1; i < 3; i++) {
      final x = size.width * i / 3;
      final y = size.height * i / 3;
      canvas.drawLine(Offset(x, size.height * .08), Offset(x, size.height * .78), paint);
      canvas.drawLine(Offset(size.width * .06, y), Offset(size.width * .94, y), paint);
    }
  }

  @override
  bool shouldRepaint(_GridPainter oldDelegate) => false;
}

/// 参考人形虚线轮廓，高度按身高、宽度按体重微调
class _MannequinPainter extends CustomPainter {
  _MannequinPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..strokeCap = StrokeCap.round;

    final head = Path()
      ..addOval(
        Rect.fromCenter(
          center: Offset(w * .5, h * .055),
          width: w * .26,
          height: h * .11,
        ),
      );
    _dash(canvas, head, paint);

    final body = Path()
      ..moveTo(w * .30, h * .145)
      ..quadraticBezierTo(w * .14, h * .30, w * .19, h * .50)
      ..lineTo(w * .30, h * .52)
      ..moveTo(w * .70, h * .145)
      ..quadraticBezierTo(w * .86, h * .30, w * .81, h * .50)
      ..lineTo(w * .70, h * .52)
      ..moveTo(w * .30, h * .29)
      ..lineTo(w * .70, h * .29)
      ..moveTo(w * .30, h * .50)
      ..lineTo(w * .70, h * .50)
      ..moveTo(w * .33, h * .52)
      ..lineTo(w * .29, h * .97)
      ..moveTo(w * .67, h * .52)
      ..lineTo(w * .71, h * .97);
    _dash(canvas, body, paint);
  }

  void _dash(Canvas canvas, Path path, Paint paint) {
    const dash = 6.0;
    const gap = 5.0;
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  @override
  bool shouldRepaint(_MannequinPainter oldDelegate) => oldDelegate.color != color;
}

/// 裁剪出敞开的外套前襟，中间留出内搭区域
class _OpenFrontClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final rect = Path()..addRect(Offset.zero & size);
    final opening = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            size.width * .30,
            size.height * .02,
            size.width * .40,
            size.height * .96,
          ),
          Radius.circular(size.width * .05),
        ),
      );
    return Path.combine(PathOperation.difference, rect, opening);
  }

  @override
  bool shouldReclip(_OpenFrontClipper oldClipper) => false;
}
