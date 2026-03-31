import 'package:featured_camera/common/strings.dart';
import 'package:flutter/material.dart';
import 'package:featured_camera/models/watermark_model.dart';

class WatermarkUtils {
  /// 预设水印位置
  static final List<Alignment> positions = [
    Alignment.bottomRight,
    Alignment.bottomLeft,
    Alignment.topRight,
    Alignment.topLeft,
    Alignment.center,
  ];

  /// 获取下一个水印位置
  static Alignment getNextPosition(Alignment current) {
    int index = positions.indexOf(current);
    if (index == positions.length) {
      return positions[0];
    }
    return positions[index+1];
  }

  /// 默认水印
  static WatermarkModel defaultWatermark() {
    return WatermarkModel(
      content: CommonStrings.strDefaultWatermarkContent,
      opacity: 0.6,
      fontSize: 16.0,
      position: Alignment.bottomRight,
    );
  }
}