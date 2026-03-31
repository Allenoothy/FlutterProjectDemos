import 'dart:typed_data';
import 'package:featured_camera/utils/screen_utils.dart';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:featured_camera/models/watermark_model.dart';
import 'package:featured_camera/common/strings.dart';

class ImageUtils {
  static const String imageExifFlag = 'Watermark';

  // 给图片添加水印并保存
  static Future<Uint8List?> addWatermarkToImage({
    required Uint8List imageBytes,
    required WatermarkModel? watermark,
    required bool saveWatermark,
  }) async {
    if (!saveWatermark || watermark == null) return imageBytes;

    // 解码图片
    img.Image? image = img.decodeImage(imageBytes);
    if (image == null) return null;

    // 将Flutter的Offset转换为图片坐标
    final screenSize = ScreenUtil.physicalSize;
    final imgWidth = image.width;
    final imgHeight = image.height;

    final dx = (watermark.offset.dx / screenSize.width) * imgWidth;
    final dy = (watermark.offset.dy / screenSize.height) * imgHeight;

    // 绘制水印文字
    img.drawString(
      image,
      watermark.content,
      font: img.arial48,
      rightJustify: true,
      wrap: true,
      color:  img.ColorRgba8(
        255,
        255,
        255,
        (watermark.opacity * 255).toInt(),
      ),
    );

    // final watermarkJson = watermark.toJson().toString();
    // image.exif[imageExifFlag] =  watermarkJson as img.IfdDirectory;

    return img.encodeJpg(image);
  }

  // 从图片解析水印信息
  static WatermarkModel? parseWatermarkFromImage(Uint8List imageBytes) {
    try {
      img.Image? image = img.decodeImage(imageBytes);
      if (image == null || !image.exif.containsKey(imageExifFlag)) {
        return null;
      }
      // 解析EXIF中的水印信息
      final watermarkStr = image.exif[imageExifFlag];

      // 简化版JSON解析（实际建议使用dart:convert）
      final map = _simpleJsonParse(watermarkStr as String);
      return WatermarkModel.fromJson(map);
    } catch (e) {
      return null;
    }
  }

  // 简易JSON解析（仅示例，实际用jsonDecode）
  static Map<String, dynamic> _simpleJsonParse(String str) {
    final cleanStr = str.replaceAll(RegExp(r'[{}"]'), '');
    final pairs = cleanStr.split(',');
    final map = <String, dynamic>{};
    for (final pair in pairs) {
      final parts = pair.split(':');
      if (parts.length == 2) {
        final key = parts[0].trim();
        final value = parts[1].trim();
        if (key == 'dx' || key == 'dy' || key == 'opacity' || key == 'fontSize') {
          map[key] = double.parse(value);
        } else {
          map[key] = value;
        }
      }
    }
    return map;
  }

  // 选择相册图片
  static Future<Uint8List?> pickImageFromGallery() async {
    // 实际需集成image_pickers或image_picker包
    // 此处为示例占位
    return null;
  }

  // 显示解析水印结果提示
  static void showWatermarkParseTip(BuildContext context, bool success) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          success
              ? '解析到水印信息'
              : '未解析到水印，将添加默认水印',
        ),
        duration: const Duration(milliseconds: 1500),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}