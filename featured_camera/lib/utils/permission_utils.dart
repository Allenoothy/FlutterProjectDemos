import 'package:featured_camera/common/strings.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/material.dart';

class PermissionUtils {
  /// 申请相机权限
  static Future<bool> requestCameraAndStorage() async {
    Map<Permission, PermissionStatus> status = await [
      Permission.camera,
      Permission.storage,
    ].request();
    bool allGranted = status[Permission.camera]!.isGranted
      && status[Permission.storage]!.isGranted;

    return allGranted;
  }

  /// 权限拒绝提示
  static void showPermissionDeniedDialog(BuildContext context) {
    showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(CommonStrings.strInsufficientPermissions),
          content: Text(CommonStrings.strCameraAndStoragePerPrompt),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(CommonStrings.strConfirm),
            ),
          ],
        ),
    );
  }
}