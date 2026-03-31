import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:featured_camera/models/camera_config_model.dart';

class CameraConfigWidget extends StatelessWidget {
  final CameraConfigModel config;
  final ValueChanged<CameraConfigModel> onConfigChanged;
  final double maxZoom;

  const CameraConfigWidget({
    super.key,
    required this.config,
    required this.onConfigChanged,
    this.maxZoom = 5.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor.withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Slider(
            value: config.zoom,
            min: 1.0,
            max: maxZoom,
            label: '缩放: ${config.zoom.toStringAsFixed(1)}x',
            activeColor: Theme.of(context).primaryColor,
            onChanged: (value) {
              onConfigChanged(config.copyWith(zoom: value));
            },
          ),
          const SizedBox(height: 12),
          DropdownButton<FlashMode>(
            value: config.flashMode,
            dropdownColor: Theme.of(context).cardColor,
            style: TextStyle(
              color: Theme.of(context).textTheme.bodyLarge?.color,
            ),
            items: const [
              DropdownMenuItem(
                value: FlashMode.off,
                child: Text('闪光灯：关闭'),
              ),
              DropdownMenuItem(
                value: FlashMode.auto,
                child: Text('闪光灯：自动'),
              ),
              DropdownMenuItem(
                value: FlashMode.always,
                child: Text('闪光灯：开启'),
              ),
            ],
            onChanged: (value) {
              if (value != null) {
                onConfigChanged(config.copyWith(flashMode: value));
              }
            },
          ),
          const SizedBox(height: 12),
          SwitchListTile(
            title: Text(
              '保存水印到图片',
              style: TextStyle(
                color: Theme.of(context).textTheme.bodyLarge?.color,
                fontSize: 14,
              ),
            ),
            value: config.saveWatermark,
            activeColor: Theme.of(context).primaryColor,
            onChanged: (value) {
              onConfigChanged(config.copyWith(saveWatermark: value));
            },
          ),
        ],
      ),
    );
  }
}