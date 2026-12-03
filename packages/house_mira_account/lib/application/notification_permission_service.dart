import 'package:flutter/foundation.dart';
import 'package:house_mira_core/config/build_flags.dart';
import 'package:permission_handler/permission_handler.dart';

enum NotificationPermissionResult { granted, denied, permanentlyDenied }

class NotificationPermissionService {
  Future<NotificationPermissionResult> requestNotificationPermission() async {
    // E2E builds pre-grant notification permission and must never block a
    // scripted flow on the OS dialog. Only the prompt is skipped; every
    // persisted permission-dependent behavior stays on the production path.
    if (BuildFlags.e2eMode) {
      return NotificationPermissionResult.granted;
    }
    try {
      final status = await Permission.notification.request();
      return _mapStatus(status);
    } on Exception {
      debugPrint('Failed to request notification permission.');
      return NotificationPermissionResult.denied;
    }
  }

  Future<bool> hasNotificationPermission() async {
    final status = await Permission.notification.status;
    return _mapStatus(status) == NotificationPermissionResult.granted;
  }

  NotificationPermissionResult _mapStatus(PermissionStatus status) {
    if (status.isGranted || status.isLimited || status.isProvisional) {
      return NotificationPermissionResult.granted;
    }
    if (status.isPermanentlyDenied) {
      return NotificationPermissionResult.permanentlyDenied;
    }
    return NotificationPermissionResult.denied;
  }
}
