import 'dart:ui' as ui;

class ScreenUtil {
  // 获取屏幕逻辑尺寸（最常用，和 MediaQuery 结果一样）
  static ui.Size get screenSize {
    final ui.FlutterView view = ui.PlatformDispatcher.instance.views.first;
    final double ratio = view.devicePixelRatio;
    return view.physicalSize / ratio;
  }

  // 获取屏幕物理尺寸
  static ui.Size get physicalSize {
    final ui.FlutterView view = ui.PlatformDispatcher.instance.views.first;
    return view.physicalSize;
  }

  // 获取像素密度
  static double get pixelRatio {
    final ui.FlutterView view = ui.PlatformDispatcher.instance.views.first;
    return view.devicePixelRatio;
  }
}