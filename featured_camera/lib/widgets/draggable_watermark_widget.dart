import 'package:flutter/material.dart';
import 'package:featured_camera/models/watermark_model.dart';

class DraggableWatermarkWidget extends StatefulWidget {
  final WatermarkModel watermark;
  final ValueChanged<WatermarkModel> onWatermarkMoved;
  final bool isVisible; // 是否显示水印

  const DraggableWatermarkWidget({
    super.key,
    required this.watermark,
    required this.onWatermarkMoved,
    this.isVisible = true,
  });

  @override
  State<DraggableWatermarkWidget> createState() => _DraggableWatermarkWidgetState();
}

class _DraggableWatermarkWidgetState extends State<DraggableWatermarkWidget> {
  late Offset _currentOffset;
  late Size _screenSize;

  @override
  void initState() {
    super.initState();
    _currentOffset = widget.watermark.offset;
    // 获取屏幕尺寸
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _screenSize = MediaQuery.of(context).size;
    });
  }

  // 限制偏移量不超出屏幕
  Offset _clampOffset(Offset offset) {
    final textWidth = widget.watermark.fontSize * widget.watermark.content.length * 0.8;
    final textHeight = widget.watermark.fontSize * 1.2;

    return Offset(
      offset.dx.clamp(0, _screenSize.width - textWidth),
      offset.dy.clamp(0, _screenSize.height - textHeight),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.isVisible) return const SizedBox.shrink();

    return Positioned(
      left: _currentOffset.dx,
      top: _currentOffset.dy,
      child: GestureDetector(
        onPanUpdate: (details) {
          setState(() {
            _currentOffset = _clampOffset(
              Offset(
                _currentOffset.dx + details.delta.dx,
                _currentOffset.dy + details.delta.dy,
              ),
            );
          });
          // 回调更新水印位置
          widget.onWatermarkMoved(
            widget.watermark.copyWith(offset: _currentOffset),
          );
        },
        child: FadeTransition(
          opacity: AlwaysStoppedAnimation(widget.watermark.opacity),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.3),
              borderRadius: BorderRadius.circular(4),
            ),
            child: Text(
              widget.watermark.content,
              style: TextStyle(
                color: Colors.white,
                fontSize: widget.watermark.fontSize,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }
}