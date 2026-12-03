import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../l10n/app_localizations.dart';
import '../services/permission_service.dart';

/// 图片选择（拍照 / 相册），拍照前统一走权限说明与申请
class ImagePickSheet {
  const ImagePickSheet._();

  static Future<File?> pick(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera_outlined),
              title: Text(l10n.fromCamera),
              onTap: () => Navigator.pop(sheetContext, ImageSource.camera),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: Text(l10n.fromGallery),
              onTap: () => Navigator.pop(sheetContext, ImageSource.gallery),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
    if (source == null) return null;

    if (source == ImageSource.camera) {
      if (!context.mounted) return null;
      final granted = await ensureCameraPermission(context);
      if (!granted) return null;
    }

    try {
      final picked = await ImagePicker().pickImage(
        source: source,
        maxWidth: 2400,
        imageQuality: 90,
      );
      if (picked == null) return null;
      return File(picked.path);
    } on Object {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.galleryFailed)));
      }
      return null;
    }
  }

  /// 申请前先说明用途：已授权直接通过，永久拒绝引导去系统设置
  static Future<bool> ensureCameraPermission(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    var status = await Permission.camera.status;
    if (status.isGranted) return true;
    if (status.isPermanentlyDenied) {
      if (!context.mounted) return false;
      await _showSettingsDialog(context);
      return false;
    }

    if (!context.mounted) return false;
    final agreed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l10n.camPermTitle),
            content: Text(l10n.camPermDesc),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l10n.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l10n.camPermGrant),
              ),
            ],
          ),
        ) ??
        false;
    if (!agreed) return false;

    status = await Permission.camera.request();
    if (status.isGranted) return true;
    if (!context.mounted) return false;

    if (status.isPermanentlyDenied) {
      await _showSettingsDialog(context);
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.camPermDenied)));
    }
    return false;
  }

  static Future<void> _showSettingsDialog(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.camPermTitle),
        content: Text(l10n.camPermPermanentlyDenied),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              PermissionService.openSettings();
            },
            child: Text(l10n.goSettings),
          ),
        ],
      ),
    );
  }
}
