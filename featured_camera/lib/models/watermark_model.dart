import 'package:flutter/cupertino.dart';

class WatermarkModel {
  final String content;
  final double opacity;
  final double fontSize;
  final Alignment position;
  final Offset offset; // 新增：手动拖动的偏移量

  WatermarkModel({
    required this.content,
    this.opacity = 0.7,
    this.fontSize = 18.0,
    this.position = Alignment.bottomRight,
    this.offset = Offset.zero,
  });

  WatermarkModel copyWith({
    String? content,
    double? opacity,
    double? fontSize,
    Alignment? position,
    Offset? offset,
  }) {
    return WatermarkModel(
      content: content ?? this.content,
      opacity: opacity ?? this.opacity,
      fontSize: fontSize ?? this.fontSize,
      position: position ?? this.position,
      offset: offset ?? this.offset,
    );
  }

  // 序列化：用于保存水印信息到图片
  Map<String, dynamic> toJson() {
    return {
      'content': content,
      'opacity': opacity,
      'fontSize': fontSize,
      'dx': offset.dx,
      'dy': offset.dy,
    };
  }

  // 反序列化：从图片解析水印
  static WatermarkModel? fromJson(Map<String, dynamic>? json) {
    if (json == null) return null;
    return WatermarkModel(
      content: json['content'] ?? '',
      opacity: json['opacity'] ?? 0.7,
      fontSize: json['fontSize'] ?? 18.0,
      offset: Offset(json['dx'] ?? 0, json['dy'] ?? 0),
    );
  }
}