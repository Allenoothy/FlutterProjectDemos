import 'dart:io';
import 'package:flutter/material.dart';
import 'package:featured_camera/utils/watermark_utils.dart';
import 'package:featured_camera/models/watermark_model.dart';
import 'package:featured_camera/common/strings.dart';
import 'package:image_pickers/image_pickers.dart';
import 'dart:typed_data';
import '../utils/image_utils.dart';
import '../widgets/draggable_watermark_widget.dart';

class ImageEditPage extends StatefulWidget {
  const ImageEditPage({super.key});

  @override
  State<ImageEditPage> createState() => _ImageEditPageState();
}

class _ImageEditPageState extends State<ImageEditPage> {
  Uint8List? _imageBytes;
  WatermarkModel? _watermark;
  bool _isLoading = false;

  // 选择图片（支持重复选择/切换图片）
  Future<void> _pickImage() async {
    setState(() => _isLoading = true);
    try {
      final result = await ImagePickers.pickerPaths(
        galleryMode: GalleryMode.all,
        selectCount: 1,
        showCamera: false,
      );
      if (result.isNotEmpty) {
        final filePath = result.first.path;
        final bytes = await File(filePath!).readAsBytes();

        final parsedWatermark = ImageUtils.parseWatermarkFromImage(bytes);
        setState(() {
          _imageBytes = bytes; // 直接覆盖，实现切换图片
          _watermark = parsedWatermark ?? WatermarkUtils.defaultWatermark();
        });

        ImageUtils.showWatermarkParseTip(context, parsedWatermark != null);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(CommonStrings.strImageSelectFailedPrompt),
            backgroundColor: Theme.of(context).colorScheme.error,
          ),
        );
      }
    } finally {
      setState(() => _isLoading = false);
    }
  }

  // 清空当前图片
  void _clearImage() {
    setState(() {
      _imageBytes = null;
      _watermark = null;
    });
  }

  // 保存图片
  Future<void> _saveImage() async {
    if (_imageBytes == null || _watermark == null) return;

    setState(() => _isLoading = true);
    try {
      final processedBytes = await ImageUtils.addWatermarkToImage(
        imageBytes: _imageBytes!,
        watermark: _watermark,
        saveWatermark: true,
      );

      if (processedBytes != null) {
        await ImagePickers.saveByteDataImageToGallery(processedBytes);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(CommonStrings.strPictureSaveSuccessPrompt),
              backgroundColor: Colors.green,
            ),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(CommonStrings.strImageSaveFailedPrompt),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _onWatermarkMoved(WatermarkModel watermark) {
    setState(() {
      _watermark = watermark;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(CommonStrings.strEditImage),
        backgroundColor: Theme.of(context).appBarTheme.backgroundColor,
        actions: [
          // 选择图片按钮
          IconButton(
            icon: const Icon(Icons.photo_library),
            onPressed: _pickImage,
            tooltip: CommonStrings.strSelectImage,
          ),

          // 清空图片按钮
          if (_imageBytes != null)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: _clearImage,
              tooltip: CommonStrings.strClearImage,
            ),

          // 保存按钮
          if (_imageBytes != null)
            TextButton(
              onPressed: _saveImage,
              child: const Text(
                CommonStrings.strSave,
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(
            color: Theme.of(context).primaryColor))
          : Column(
        children: [
          Expanded(
            child: _imageBytes == null
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_library, size: 80,
                      color: Theme.of(context).disabledColor),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: _pickImage,
                    child: const Text(CommonStrings.strSelectAlbumImages,
                        style: TextStyle(fontSize: 18)),
                  ),
                ],
              ),
            )
                : Stack(
              children: [
                Center(
                  child: Image.memory(
                    _imageBytes!,
                    fit: BoxFit.contain,
                    width: double.infinity,
                    height: double.infinity,
                  ),
                ),
                if (_watermark != null)
                  DraggableWatermarkWidget(
                    watermark: _watermark!,
                    onWatermarkMoved: _onWatermarkMoved,
                  ),
              ],
            ),
          ),
        ],
      ),
      // 已经选择图片后隐藏FAB
      floatingActionButton: _imageBytes == null
          ? FloatingActionButton(
        onPressed: _pickImage,
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add_photo_alternate),
      )
          : null,
    );
  }
}