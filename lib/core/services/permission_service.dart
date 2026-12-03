import 'package:permission_handler/permission_handler.dart';

enum CameraPermissionState { granted, denied, permanentlyDenied }

/// 相机权限封装：区分「拒绝」与「永久拒绝」，供拍照与预览页复用
class PermissionService {
  const PermissionService._();

  static Future<CameraPermissionState> ensureCamera() async {
    var status = await Permission.camera.status;
    if (status.isGranted) return CameraPermissionState.granted;
    if (status.isPermanentlyDenied) {
      return CameraPermissionState.permanentlyDenied;
    }

    status = await Permission.camera.request();
    if (status.isGranted) return CameraPermissionState.granted;
    if (status.isPermanentlyDenied) {
      return CameraPermissionState.permanentlyDenied;
    }
    return CameraPermissionState.denied;
  }

  static Future<bool> openSettings() => openAppSettings();
}
