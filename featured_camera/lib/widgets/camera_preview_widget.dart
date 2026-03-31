import 'package:featured_camera/common/strings.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter/services.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:featured_camera/models/watermark_model.dart';
import 'package:featured_camera/widgets/draggable_watermark_widget.dart';

class CameraPreviewWidget extends StatefulWidget {
  final CameraController controller;
  final WatermarkModel watermark;
  final ValueChanged<WatermarkModel> onWatermarkMoved;
  final bool isTakingPhoto;
  final bool showWatermark; // 是否显示水印

  const CameraPreviewWidget({
    super.key,
    required this.controller,
    required this.watermark,
    required this.onWatermarkMoved,
    required this.isTakingPhoto,
    this.showWatermark = true,
  });

  @override
  State<StatefulWidget> createState() => _CameraPreviewWidgetState();
}

class _CameraPreviewWidgetState extends State<CameraPreviewWidget> {
  @override
  Widget build(BuildContext context) {
    SystemChrome.setEnabledSystemUIMode(
      SystemUiMode.immersiveSticky,
    );
    return Stack(
      children: [
        // 相机预览层
        CameraPreview(widget.controller),

        // 可拖动水印层
        DraggableWatermarkWidget(
          watermark: widget.watermark,
          onWatermarkMoved: widget.onWatermarkMoved,
          isVisible: widget.showWatermark,
        ),

        // 拍照加载动画
        if (widget.isTakingPhoto)
          Container(
            color: Colors.black38,
            child: const Center(
              child: SpinKitRing(
                color: Color.fromRGBO(255, 255, 255, 0.8),
                size: 50,
              ),
            ),
          ),

        // 手势提示
        const Positioned(
          top: 40,
          left: 0,
          right: 0,
          child: Center(
            child: Text(
              CommonStrings.strDragToChangePosPrompt,
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
              ),
            ),
          ),
        )
      ],
    );
  }
}