import 'package:camera/camera.dart';

class CameraConfigModel {
  final double zoom; // 缩放比例
  final FlashMode flashMode; // 闪光灯模式
  final bool saveWatermark; // 是否保存水印

  CameraConfigModel({
    this.zoom = 1.0,
    this.flashMode = FlashMode.off,
    this.saveWatermark = true,
  });

  CameraConfigModel copyWith({
    double? zoom,
    FlashMode? flashMode,
    bool? saveWatermark,
  }) {
    return CameraConfigModel(
      zoom: zoom ?? this.zoom,
      flashMode: flashMode ?? this.flashMode,
      saveWatermark: saveWatermark ?? this.saveWatermark,
    );
  }
}