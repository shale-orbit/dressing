import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../l10n/app_localizations.dart';
import 'permission_service.dart';

/// 相机权限流程：先说明用途再申请，永久拒绝时引导去系统设置
Future<bool> ensureCameraPermission(BuildContext context) async {
  final l10n = AppLocalizations.of(context);
  var status = await Permission.camera.status;
  if (status.isGranted) return true;
  if (status.isPermanentlyDenied) {
    if (!context.mounted) return false;
    await showCameraSettingsDialog(context);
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
    await showCameraSettingsDialog(context);
  } else {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(l10n.camPermDenied)));
  }
  return false;
}

Future<void> showCameraSettingsDialog(BuildContext context) async {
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
