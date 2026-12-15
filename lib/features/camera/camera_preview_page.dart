import 'dart:io';
import 'dart:ui' as ui;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../../app_scope.dart';
import '../../core/i18n/enum_labels.dart';
import '../../core/services/camera_permission_flow.dart';
import '../../core/services/permission_service.dart';
import '../../core/theme/app_colors.dart';
import '../../data/models/clothes.dart';
import '../../data/models/enums.dart';
import '../../data/services/cutout_service.dart';
import '../../data/services/pose_service.dart';
import '../../l10n/app_localizations.dart';
import 'tryon_composer.dart';

/// 上身预览：拍照 → 手动两点校准 → 服装网格变形合成 → 保存效果图
///
/// 首版不做实时姿态跟踪，用「肩线中点 + 裆点」两个锚点推导服装版型，
/// 服装图层以双线性网格贴合，并叠加腋下/腰侧的接触阴影与边缘羽化。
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

enum _Stage { capture, compose }

class _CameraPreviewPageState extends State<CameraPreviewPage>
    with WidgetsBindingObserver {
  final GlobalKey _captureKey = GlobalKey();
  final ImagePicker _picker = ImagePicker();

  CameraController? _controller;
  List<CameraDescription> _cameras = const [];
  int _cameraIndex = 0;
  bool _starting = true;
  _CameraError? _error;

  _Stage _stage = _Stage.capture;
  bool _muted = false;
  bool _busy = false;
  bool _loadingGarments = false;

  ui.Image? _photo;
  ui.Image? _topImage;
  ui.Image? _bottomImage;

  Clothes? _upper;
  Clothes? _bottom;

  bool _showTop = true;
  bool _showBottom = true;
  double _brightness = 1;
  double _garmentOpacity = 1;

  /// 手动拖拽/缩放衣服产生的微调量
  GarmentAdjust _topAdjust = GarmentAdjust.identity;
  GarmentAdjust _bottomAdjust = GarmentAdjust.identity;
  GarmentAdjust? _dragBase;
  Offset _dragShift = Offset.zero;
  double _dragStartScale = 1;
  bool _dragTop = true;

  Offset? _shoulder;
  Offset? _crotch;
  Offset? _ankle;
  double _shoulderWidth = 0;
  double _hipWidth = 0;
  bool _autoAligned = false;
  bool _showHandles = false;
  Size _sourceImageSize = Size.zero;
  Size _stageSize = Size.zero;

  bool _permissionAsked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _upper = widget.initialItems
        .where((item) => item.type.isUpper)
        .firstOrNull;
    _bottom = widget.initialItems
        .where((item) => item.type.isBottom)
        .firstOrNull;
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
    } else if (state == AppLifecycleState.resumed &&
        _stage == _Stage.capture &&
        _error == null) {
      _startCamera();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _disposeController();
    super.dispose();
  }

  Future<void> _shoot() async {
    if (_busy) return;
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) return;
    setState(() => _busy = true);
    if (!_muted) {
      await SystemSound.play(SystemSoundType.click);
      await HapticFeedback.mediumImpact();
    }
    try {
      final file = await controller.takePicture();
      await _enterCompose(file.path);
    } on Object {
      if (mounted) {
        setState(() => _busy = false);
        _showToast(AppLocalizations.of(context).cameraInitFailed);
      }
    }
  }

  Future<void> _pickFromGallery() async {
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1800,
      );
      if (picked == null) return;
      setState(() => _busy = true);
      await _enterCompose(picked.path);
    } on Object {
      if (mounted) {
        setState(() => _busy = false);
        _showToast(AppLocalizations.of(context).cameraInitFailed);
      }
    }
  }

  /// 进入合成阶段：解码人像、抠出两件服装，并用 ML Kit 自动对齐肩线与裆点
  Future<void> _enterCompose(String path) async {
    final l10n = AppLocalizations.of(context);
    try {
      final bytes = await File(path).readAsBytes();
      final photo = await _decode(bytes);
      final sourceSize = await _readSourceSize(bytes, photo);
      if (!mounted) return;
      setState(() {
        _photo = photo;
        _sourceImageSize = sourceSize;
        _stage = _Stage.compose;
        _busy = true;
        _loadingGarments = true;
        _shoulder = Offset(_stageSize.width * .5, _stageSize.height * .30);
        _crotch = Offset(_stageSize.width * .5, _stageSize.height * .56);
        _ankle = null;
        _shoulderWidth = 0;
        _hipWidth = 0;
        _autoAligned = false;
        _showHandles = false;
        _topAdjust = GarmentAdjust.identity;
        _bottomAdjust = GarmentAdjust.identity;
      });
      await _disposeController();
      await Future.wait([_loadGarments(), _autoAlign(path)]);
      if (!mounted) return;
      setState(() {
        _loadingGarments = false;
        _busy = false;
      });
      if (_autoAligned) {
        _showToast(l10n.autoAligned);
      } else {
        setState(() => _showHandles = true);
        _showToast(l10n.alignHint);
      }
    } on Object {
      if (!mounted) return;
      setState(() => _busy = false);
      _showToast(l10n.cameraInitFailed);
    }
  }

  /// 读取照片的原始像素尺寸，供姿态识别归一化使用。
  /// 编码尺寸可能是未旋转的，与已按 EXIF 旋转的显示尺寸对不上时交换宽高。
  Future<Size> _readSourceSize(Uint8List bytes, ui.Image displayed) async {
    try {
      final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
      final descriptor = await ui.ImageDescriptor.encoded(buffer);
      var width = descriptor.width.toDouble();
      var height = descriptor.height.toDouble();
      descriptor.dispose();
      buffer.dispose();
      final target = displayed.width / displayed.height;
      if ((width / height - target).abs() > (height / width - target).abs()) {
        final swap = width;
        width = height;
        height = swap;
      }
      return Size(width, height);
    } on Object {
      return Size(displayed.width.toDouble(), displayed.height.toDouble());
    }
  }

  /// 用姿态识别结果自动摆放锚点；识别不到就退回手动校准
  Future<void> _autoAlign(String path) async {
    final photo = _photo;
    if (photo == null || _stageSize == Size.zero) return;
    // 关键点坐标是「照片原始像素」空间，而 [photo] 已被缩小用于显示，
    // 必须按原始尺寸归一化，否则锚点会被整体放大偏移
    final imageSize = _sourceImageSize == Size.zero
        ? Size(photo.width.toDouble(), photo.height.toDouble())
        : _sourceImageSize;
    final anchors = await PoseService.instance.detectAnchors(
      path: path,
      imageSize: imageSize,
      displayRect: containRect(imageSize, _stageSize),
    );
    if (!mounted || anchors == null) return;
    setState(() {
      _shoulder = anchors.shoulder;
      _crotch = anchors.crotch;
      _ankle = anchors.ankle;
      _shoulderWidth = anchors.shoulderWidth;
      _hipWidth = anchors.hipWidth;
      _autoAligned = true;
      _showHandles = false;
    });
  }

  Future<void> _loadGarments() async {
    final scope = AppScope.read(context);
    final service = CutoutService(scope.images);
    final topClothes = _upper;
    final bottomClothes = _bottom;

    if (topClothes != null && _topImage == null) {
      final file = await service.cutoutFor(topClothes);
      if (file != null) {
        final image = await _decode(await file.readAsBytes());
        if (mounted) setState(() => _topImage = image);
      }
    }
    if (bottomClothes != null && _bottomImage == null) {
      final file = await service.cutoutFor(bottomClothes);
      if (file != null) {
        final image = await _decode(await file.readAsBytes());
        if (mounted) setState(() => _bottomImage = image);
      }
    }
  }

  Future<ui.Image> _decode(Uint8List bytes) async {
    final codec = await ui.instantiateImageCodec(bytes, targetWidth: 1200);
    final frame = await codec.getNextFrame();
    return frame.image;
  }

  /// 重拍：清掉当前合成，回到取景
  Future<void> _retake() async {
    setState(() {
      _stage = _Stage.capture;
      _photo = null;
      _sourceImageSize = Size.zero;
      _shoulder = null;
      _crotch = null;
      _ankle = null;
      _shoulderWidth = 0;
      _hipWidth = 0;
      _autoAligned = false;
      _showHandles = false;
      _brightness = 1;
      _garmentOpacity = 1;
      _showTop = true;
      _showBottom = true;
      _topAdjust = GarmentAdjust.identity;
      _bottomAdjust = GarmentAdjust.identity;
      _error = null;
    });
    await _startCamera();
  }

  void _reset() {
    setState(() {
      _brightness = 1;
      _garmentOpacity = 1;
      _shoulder = Offset(_stageSize.width * .5, _stageSize.height * .30);
      _crotch = Offset(_stageSize.width * .5, _stageSize.height * .56);
      _ankle = null;
      _shoulderWidth = 0;
      _hipWidth = 0;
      _autoAligned = false;
      _showHandles = true;
      _topAdjust = GarmentAdjust.identity;
      _bottomAdjust = GarmentAdjust.identity;
    });
  }

  Future<void> _save() async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    final images = AppScope.read(context).images;
    final boundary =
        _captureKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null) return;
    setState(() => _busy = true);
    try {
      final image = await boundary.toImage(pixelRatio: 2);
      final data = await image.toByteData(format: ui.ImageByteFormat.png);
      if (data == null) throw StateError('encode failed');
      await images.savePng(data.buffer.asUint8List(), prefix: 'shot');
      if (!mounted) return;
      _showToast(l10n.capturedToast);
    } on Object {
      if (!mounted) return;
      _showToast(l10n.cameraInitFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showToast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          duration: const Duration(milliseconds: 1600),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  void _syncStage(Size size) {
    if (size == Size.zero || size == _stageSize) return;
    final previous = _stageSize;
    _stageSize = size;
    if (_shoulder == null || _crotch == null || previous == Size.zero) {
      _shoulder ??= Offset(size.width * .5, size.height * .30);
      _crotch ??= Offset(size.width * .5, size.height * .56);
    }
  }

  /// 自动版型 + 用户手动微调后的服装布局
  TryOnLayout? _buildLayout() {
    final shoulder = _shoulder;
    final crotch = _crotch;
    if (shoulder == null || crotch == null) return null;
    return TryOnLayout(
      shoulder: shoulder,
      crotch: crotch,
      shoulderWidth: _shoulderWidth > 0 ? _shoulderWidth : null,
      hipWidth: _hipWidth > 0 ? _hipWidth : null,
      ankle: _ankle,
      topAspect: _topImage == null ? null : _topImage!.height / _topImage!.width,
      bottomAspect:
          _bottomImage == null ? null : _bottomImage!.height / _bottomImage!.width,
      topAdjust: _topAdjust,
      bottomAdjust: _bottomAdjust,
    );
  }

  /// 判断这次拖拽作用在哪件衣服上：优先命中点，其次取更近的一件
  void _beginGarmentDrag(Offset local, TryOnLayout layout) {
    _dragBase = null;
    final hasTop = _showTop && _topImage != null;
    final hasBottom = _showBottom && _bottomImage != null;
    if (!hasTop && !hasBottom) return;

    var targetTop = hasTop;
    if (hasTop && hasBottom) {
      final inTop = layout.top.bounds.contains(local);
      final inBottom = layout.bottom.bounds.contains(local);
      if (inTop != inBottom) {
        targetTop = inTop;
      } else if (!inTop) {
        targetTop = (local - layout.top.bounds.center).distance <=
            (local - layout.bottom.bounds.center).distance;
      }
    }

    final adjust = targetTop ? _topAdjust : _bottomAdjust;
    _dragTop = targetTop;
    _dragBase = adjust;
    _dragShift = adjust.shift;
    _dragStartScale = adjust.scale;
  }

  /// 单指拖动平移，双指捏合缩放；偏移量做边界约束，避免把衣服拖出画面
  void _updateGarmentDrag(ScaleUpdateDetails details, TryOnLayout layout) {
    if (_dragBase == null) return;
    _dragShift += details.focalPointDelta;
    final scale = (_dragStartScale * details.scale).clamp(.5, 2.5);

    final current = _dragTop ? _topAdjust : _bottomAdjust;
    final quad = _dragTop ? layout.top : layout.bottom;
    // 缩放围绕未微调时的中心进行，这里先还原中心再叠加新偏移
    final baseCenter = quad.bounds.center - current.shift;
    const margin = 24.0;
    final center = baseCenter + _dragShift;
    final clamped = Offset(
      center.dx.clamp(margin, (_stageSize.width - margin).clamp(margin, 4096.0)),
      center.dy.clamp(margin, (_stageSize.height - margin).clamp(margin, 4096.0)),
    );
    final shift = _dragShift + (clamped - center);
    _dragShift = shift;

    setState(() {
      final next = GarmentAdjust(shift: shift, scale: scale);
      if (_dragTop) {
        _topAdjust = next;
      } else {
        _bottomAdjust = next;
      }
    });
  }

  /// 微调模式下铺满预览的手势层：拖拽/缩放衣服
  Widget _garmentGestureLayer(TryOnLayout layout) {
    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onScaleStart: (details) =>
          _beginGarmentDrag(details.localFocalPoint, layout),
      onScaleUpdate: (details) => _updateGarmentDrag(details, layout),
      onScaleEnd: (_) => _dragBase = null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      backgroundColor: Colors.black,
      body: LayoutBuilder(
        builder: (context, constraints) {
          _syncStage(constraints.biggest);
          final composing = _stage == _Stage.compose && _photo != null;
          final layout = composing ? _buildLayout() : null;
          return Stack(
            fit: StackFit.expand,
            children: [
              Positioned.fill(
                child: RepaintBoundary(
                  key: _captureKey,
                  child: composing && layout != null
                      ? CustomPaint(
                          painter: TryOnPainter(
                            photo: _photo!,
                            topImage: _topImage,
                            bottomImage: _bottomImage,
                            layout: layout,
                            brightness: _brightness,
                            garmentOpacity: _garmentOpacity,
                            showTop: _showTop && _topImage != null,
                            showBottom: _showBottom && _bottomImage != null,
                            showHandles: false,
                          ),
                        )
                      : _cameraLayer(),
                ),
              ),
              if (composing && layout != null) ...[
                if (_showHandles)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _GarmentFramePainter(
                          quads: [
                            if (_showBottom && _bottomImage != null)
                              layout.bottom,
                            if (_showTop && _topImage != null) layout.top,
                          ],
                        ),
                      ),
                    ),
                  ),
                // 拖拽/缩放衣服始终可用，微调模式下额外给出虚线边框提示
                Positioned.fill(child: _garmentGestureLayer(layout)),
              ],
              if (composing && _showHandles) ..._handles(),
              if (!composing) _guideOverlay(),
              _topBar(l10n, composing),
              if (_upper != null || _bottom != null) _garmentRail(composing),
              if (_error != null && !composing) _errorOverlay(l10n),
              _bottomSheet(l10n, composing),
              if (_busy || _loadingGarments) _busyOverlay(l10n),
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
            colors: [Color(0xFF33333A), Color(0xFF1B1B1F), Color(0xFF121215)],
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

  /// 取景辅助：一条竖线标尺，帮助把全身拍正
  Widget _guideOverlay() {
    return Positioned.fill(
      child: IgnorePointer(
        child: Center(
          child: FractionallySizedBox(
            heightFactor: .62,
            child: Container(
              width: 1,
              color: Colors.white.withValues(alpha: .16),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _handles() {
    final shoulder = _shoulder;
    final crotch = _crotch;
    if (shoulder == null || crotch == null) return const [];
    return [
      _anchorHandle(
        key: 'shoulder',
        point: shoulder,
        label: '肩',
        hint: AppLocalizations.of(context).alignHint,
        onMove: (next) => setState(() => _shoulder = next),
      ),
      _anchorHandle(
        key: 'crotch',
        point: crotch,
        label: '裆',
        hint: AppLocalizations.of(context).alignHint,
        onMove: (next) => setState(() => _crotch = next),
      ),
    ];
  }

  Widget _anchorHandle({
    required String key,
    required Offset point,
    required String label,
    required String hint,
    required ValueChanged<Offset> onMove,
  }) {
    return Positioned(
      key: ValueKey(key),
      left: point.dx - 26,
      top: point.dy - 26,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onPanUpdate: (details) => onMove(point + details.delta),
        child: Tooltip(
          message: hint,
          child: SizedBox(
            width: 52,
            height: 52,
            child: CustomPaint(painter: _AnchorPainter(label: label)),
          ),
        ),
      ),
    );
  }

  Widget _topBar(AppLocalizations l10n, bool composing) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: SafeArea(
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: .38),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: .14),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          l10n.previewTitle,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.darkInk,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        if (!composing) ...[
                          const SizedBox(width: 8),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.accent,
                              boxShadow: [
                                BoxShadow(
                                  color:
                                      AppColors.accent.withValues(alpha: .35),
                                  blurRadius: 6,
                                  spreadRadius: 1,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            'LIVE',
                            style: TextStyle(
                              fontSize: 10,
                              letterSpacing: .6,
                              color: Colors.white.withValues(alpha: .62),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              if (!composing) ...[
                _GlassButton(
                  icon: Icons.photo_library_rounded,
                  tooltip: l10n.fromGallery,
                  onTap: _pickFromGallery,
                ),
                const SizedBox(width: 10),
              ],
              _GlassButton(
                icon: _muted
                    ? Icons.volume_off_rounded
                    : Icons.volume_up_rounded,
                active: _muted,
                onTap: () => setState(() => _muted = !_muted),
              ),
              const SizedBox(width: 10),
              if (composing)
                _GlassButton(
                  icon: Icons.camera_alt_rounded,
                  tooltip: l10n.retakePhoto,
                  onTap: _retake,
                )
              else
                _GlassButton(
                  icon: Icons.cameraswitch_rounded,
                  tooltip: l10n.flipCamera,
                  onTap: _flipCamera,
                ),
            ],
          ),
        ),
      ),
    );
  }

  /// 右侧两张竖向卡片：上衣 / 裤子，点击开关该层
  Widget _garmentRail(bool composing) {
    return Positioned(
      right: 12,
      top: _stageSize.height * .30,
      child: Column(
        children: [
          if (_upper != null) ...[
            _garmentCard(
              label: _upper!.type.label(AppLocalizations.of(context)),
              icon: Icons.checkroom_rounded,
              image: _topImage,
              active: _showTop,
              onTap: () => setState(() => _showTop = !_showTop),
            ),
            const SizedBox(height: 12),
          ],
          if (_bottom != null)
            _garmentCard(
              label: _bottom!.type.label(AppLocalizations.of(context)),
              icon: Icons.accessibility_new_rounded,
              image: _bottomImage,
              active: _showBottom,
              onTap: () => setState(() => _showBottom = !_showBottom),
            ),
        ],
      ),
    );
  }

  Widget _garmentCard({
    required String label,
    required IconData icon,
    required ui.Image? image,
    required bool active,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        width: 62,
        height: 74,
        decoration: BoxDecoration(
          color: active
              ? AppColors.accent.withValues(alpha: .16)
              : Colors.black.withValues(alpha: .38),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: active ? AppColors.accent : Colors.white.withValues(alpha: .14),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 30,
              height: 30,
              child: image == null
                  ? Icon(
                      icon,
                      size: 20,
                      color: active ? AppColors.accent : Colors.white70,
                    )
                  : RawImage(image: image, fit: BoxFit.contain),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                color: active ? const Color(0xFFB8FFD9) : Colors.white70,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _errorOverlay(AppLocalizations l10n) {
    final isPermission = _error == _CameraError.permission;
    return Positioned.fill(
      child: Container(
        color: Colors.black.withValues(alpha: .78),
        alignment: Alignment.center,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 40),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isPermission
                    ? Icons.no_photography_rounded
                    : Icons.videocam_off_rounded,
                color: Colors.white70,
                size: 34,
              ),
              const SizedBox(height: 14),
              Text(
                isPermission
                    ? l10n.camPermPermanentlyDenied
                    : l10n.cameraUnavailable,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
              const SizedBox(height: 18),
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
              const SizedBox(height: 10),
              TextButton(
                onPressed: _pickFromGallery,
                child: Text(
                  l10n.fromGallery,
                  style: const TextStyle(color: AppColors.accent),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _busyOverlay(AppLocalizations l10n) {
    return Positioned.fill(
      child: IgnorePointer(
        child: Container(
          color: Colors.black.withValues(alpha: .55),
          alignment: Alignment.center,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(
                width: 28,
                height: 28,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: AppColors.accent,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                l10n.cutoutProcessing,
                style: const TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _bottomSheet(AppLocalizations l10n, bool composing) {
    final pref = AppScope.of(context).prefs.value;
    final count = [
      if (_showTop && _upper != null) 1,
      if (_showBottom && _bottom != null) 1,
    ].length;
    return Positioned(
      left: 0,
      right: 0,
      bottom: 0,
      child: Container(
        padding: EdgeInsets.fromLTRB(
          20,
          22,
          20,
          16 + MediaQuery.viewPaddingOf(context).bottom,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              const Color(0xFF0C0C0E).withValues(alpha: 0),
              const Color(0xFF0C0C0E).withValues(alpha: .78),
              const Color(0xFF0C0C0E).withValues(alpha: .97),
            ],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (composing) ...[
              _infoChip(
                _showHandles
                    ? l10n.fitHint
                    : (_autoAligned ? l10n.autoAligned : l10n.alignHint),
              ),
              const SizedBox(height: 10),
            ],
            Row(
              children: [
                SizedBox(
                  width: 134,
                  child: Row(
                    children: [
                      _GlassButton(
                        icon: Icons.save_alt_rounded,
                        tooltip: l10n.save,
                        onTap: composing ? _save : null,
                        enabled: composing,
                      ),
                      const SizedBox(width: 10),
                      _GlassButton(
                        icon: Icons.restart_alt_rounded,
                        tooltip: l10n.resetAdjust,
                        onTap: _reset,
                      ),
                      const SizedBox(width: 10),
                      _GlassButton(
                        icon: Icons.tune_rounded,
                        tooltip: l10n.fineTune,
                        active: _showHandles,
                        enabled: composing,
                        onTap: () =>
                            setState(() => _showHandles = !_showHandles),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Center(
                    child: _shutter(l10n, composing),
                  ),
                ),
                SizedBox(
                  width: 134,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      _GlassButton(
                        icon: Icons.contrast_rounded,
                        tooltip: l10n.brightnessLabel,
                        onTap: () => setState(
                          () => _brightness =
                              _brightness >= 1.3 ? .8 : _brightness + .1,
                        ),
                      ),
                      const SizedBox(width: 10),
                      _GlassButton(
                        icon: Icons.close_rounded,
                        tooltip: l10n.close,
                        onTap: () => Navigator.pop(context),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _styleChip(widget.initialStyle.label(l10n)),
                const SizedBox(width: 8),
                _infoChip(l10n.pieceCount(count)),
                const SizedBox(width: 8),
                _infoChip('${pref.height}cm·${pref.weight}kg'),
              ],
            ),
            const SizedBox(height: 4),
            _brightnessRow(),
          ],
        ),
      ),
    );
  }

  Widget _shutter(AppLocalizations l10n, bool composing) {
    return GestureDetector(
      onTap: composing ? _save : _shoot,
      child: Tooltip(
        message: composing ? l10n.save : l10n.capture,
        child: Container(
          width: 74,
          height: 74,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 3),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: composing ? Colors.white : AppColors.accent,
              boxShadow: [
                BoxShadow(
                  color: (composing ? Colors.white : AppColors.accent)
                      .withValues(alpha: .35),
                  blurRadius: 16,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Icon(
              composing ? Icons.download_rounded : Icons.camera_alt_rounded,
              color: AppColors.accentInk,
              size: 24,
            ),
          ),
        ),
      ),
    );
  }

  Widget _brightnessRow() {
    return SizedBox(
      width: 240,
      child: Row(
        children: [
          Icon(Icons.brightness_low_rounded,
              size: 15, color: Colors.white.withValues(alpha: .5)),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 2,
                activeTrackColor: Colors.white.withValues(alpha: .70),
                inactiveTrackColor: Colors.white.withValues(alpha: .22),
                thumbColor: AppColors.darkInk,
                overlayShape:
                    const RoundSliderOverlayShape(overlayRadius: 12),
                thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
              ),
              child: Slider(
                value: _brightness,
                min: .6,
                max: 1.5,
                onChanged: (value) => setState(() => _brightness = value),
              ),
            ),
          ),
          Icon(Icons.brightness_high_rounded,
              size: 15, color: Colors.white.withValues(alpha: .5)),
        ],
      ),
    );
  }

  Widget _styleChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.accent,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: AppColors.accentInk,
        ),
      ),
    );
  }

  Widget _infoChip(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: .05),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: .14)),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          color: Colors.white.withValues(alpha: .62),
        ),
      ),
    );
  }
}

enum _CameraError { permission, unavailable, failed }

/// 微调模式下给可拖拽的服装描边：虚线外框 + 四角圆点
class _GarmentFramePainter extends CustomPainter {
  const _GarmentFramePainter({required this.quads});

  final List<GarmentQuad> quads;

  @override
  void paint(Canvas canvas, Size size) {
    final outline = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = AppColors.accent.withValues(alpha: .8);
    for (final quad in quads) {
      final path = quad.toPath();
      _dashPath(canvas, path, outline);
      final dot = Paint()..color = AppColors.accent;
      for (final corner in [
        quad.topLeft,
        quad.topRight,
        quad.bottomRight,
        quad.bottomLeft,
      ]) {
        canvas.drawCircle(corner, 4.5, dot);
      }
    }
  }

  void _dashPath(Canvas canvas, Path path, Paint paint) {
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = (distance + 8).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance = end + 6;
      }
    }
  }

  @override
  bool shouldRepaint(_GarmentFramePainter oldDelegate) {
    if (oldDelegate.quads.length != quads.length) return true;
    for (var i = 0; i < quads.length; i++) {
      final a = oldDelegate.quads[i];
      final b = quads[i];
      if (a.topLeft != b.topLeft ||
          a.topRight != b.topRight ||
          a.bottomRight != b.bottomRight ||
          a.bottomLeft != b.bottomLeft) {
        return true;
      }
    }
    return false;
  }
}

/// 锚点手柄：白环 + 绿色圆心 + 标签
class _AnchorPainter extends CustomPainter {
  const _AnchorPainter({required this.label});

  final String label;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    canvas.drawCircle(
      center,
      18,
      Paint()..color = Colors.black.withValues(alpha: .32),
    );
    canvas.drawCircle(
      center,
      18,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: .92),
    );
    canvas.drawCircle(center, 6, Paint()..color = AppColors.accent);

    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, center + const Offset(-5, 21));
  }

  @override
  bool shouldRepaint(_AnchorPainter oldDelegate) => oldDelegate.label != label;
}

class _GlassButton extends StatelessWidget {
  const _GlassButton({
    required this.icon,
    required this.onTap,
    this.tooltip,
    this.active = false,
    this.enabled = true,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final bool active;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final enabledColor = active ? AppColors.accent : AppColors.darkInk;
    final button = GestureDetector(
      onTap: enabled ? onTap : null,
      child: Opacity(
        opacity: enabled ? 1 : .4,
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
          child: Icon(icon, size: 18, color: enabledColor),
        ),
      ),
    );
    if (tooltip == null) return button;
    return Tooltip(message: tooltip!, child: button);
  }
}
