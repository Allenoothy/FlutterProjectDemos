import 'dart:typed_data';
import 'package:featured_camera/models/watermark_model.dart';
import 'package:featured_camera/utils/permission_utils.dart';
import 'package:featured_camera/utils/watermark_utils.dart';
import 'package:featured_camera/widgets/camera_config_widget.dart';
import 'package:featured_camera/widgets/camera_preview_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:camera/camera.dart';
import 'package:image_pickers/image_pickers.dart';
import 'package:featured_camera/common/strings.dart';
import 'package:featured_camera/utils/image_utils.dart';
import '../models/camera_config_model.dart';

class CameraPage extends StatefulWidget {
  const CameraPage({
    super.key,
  });

  @override
  State<CameraPage> createState() => _CameraPageState();
}

class _CameraPageState extends State<CameraPage>
    with SingleTickerProviderStateMixin {
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  WatermarkModel? _watermark;
  CameraConfigModel? _cameraConfig;
  double _maxCameraZoomLevel = 0.0;
  bool _isLoading = true;
  bool _isTakingPhoto = false;
  bool _showConfigPanel = false;
  late AnimationController _panelAnimationController;
  late Animation<double> _panelAnimation;

  @override
  void initState() {
    super.initState();
    _initCamera(context);
    _watermark = WatermarkUtils.defaultWatermark();
    _cameraConfig = CameraConfigModel();

    _panelAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _panelAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _panelAnimationController,
        curve: Curves.easeInOut,
      ),
    );
  }

  Future<void> _initCamera(BuildContext ctx) async {
    setState(() => _isLoading = true);

    bool hasPermission = await PermissionUtils.requestCameraAndStorage();
    if (!hasPermission) {
      PermissionUtils.showPermissionDeniedDialog(ctx);
      setState(() => _isLoading = false);
      return;
    }

    try {
      _cameras = await availableCameras();
      if (_cameras.isEmpty) return;

      _cameraController = CameraController(
        _cameras.first,
        ResolutionPreset.high,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await _cameraController!.initialize();
      await _cameraController!.setFlashMode(_cameraConfig!.flashMode);
      await _cameraController!.setZoomLevel(_cameraConfig!.zoom);
      _maxCameraZoomLevel = await _cameraController!.getMaxZoomLevel();
    } catch (e) {
      print("相机初始化失败：$e");
    }

    if (mounted) {
      setState(() => _isLoading = false);
    }
  }

  void _onWatermarkMoved(WatermarkModel watermark) {
    setState(() => _watermark = watermark);
  }

  void _onConfigChanged(CameraConfigModel config) {
    setState(() => _cameraConfig = config);
    _cameraController?.setFlashMode(config.flashMode);
    _cameraController?.setZoomLevel(config.zoom);
  }

  Future<void> _takePhoto() async {
    if (_cameraController == null ||
        _isTakingPhoto ||
        !_cameraController!.value.isInitialized) return;

    setState(() => _isTakingPhoto = true);
    try {
      final XFile photo = await _cameraController!.takePicture();
      final Uint8List photoBytes = await photo.readAsBytes();

      final Uint8List? processedBytes = await ImageUtils.addWatermarkToImage(
        imageBytes: photoBytes,
        watermark: _cameraConfig?.saveWatermark ?? false ? _watermark : null,
        saveWatermark: _cameraConfig?.saveWatermark ?? false,
      );

      if (processedBytes == null) {
        throw Exception('图片处理失败');
      }

      final result =
      await ImagePickers.saveByteDataImageToGallery(processedBytes);
      if (result != null && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(CommonStrings.strPictureSaveSuccessPrompt),
            behavior: SnackBarBehavior.floating,
            backgroundColor: Colors.green,
            duration: const Duration(milliseconds: 1500),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${CommonStrings.strPhotoTakeFailedPrompt}：$e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isTakingPhoto = false);
      }
    }
  }

  void _toggleConfigPanel() {
    setState(() => _showConfigPanel = !_showConfigPanel);
    _showConfigPanel
        ? _panelAnimationController.forward()
        : _panelAnimationController.reverse();
  }

  @override
  void dispose() {
    _cameraController?.dispose();
    _panelAnimationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading ||
        _cameraController == null ||
        !_cameraController!.value.isInitialized ||
        _watermark == null ||
        _cameraConfig == null) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: const Center(
          child: SpinKitFadingCircle(
            color: Colors.blue,
            size: 40,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          CameraPreviewWidget(
            controller: _cameraController!,
            watermark: _watermark!,
            onWatermarkMoved: _onWatermarkMoved,
            isTakingPhoto: _isTakingPhoto,
            showWatermark: _cameraConfig!.saveWatermark,
          ),

          Positioned(
            top: 40,
            left: 20,
            child: GestureDetector(
              onTap: () {
                Navigator.restorablePopAndPushNamed(context,
                    RouteStrings.strIndex);
              },
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: Colors.black54, // 半透明灰黑
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),

          if (_showConfigPanel)
            Positioned(
              bottom: 120,
              left: 20,
              right: 20,
              child: FadeTransition(
                opacity: _panelAnimation,
                child: ScaleTransition(
                  scale: _panelAnimation,
                  child: CameraConfigWidget(
                    config: _cameraConfig!,
                    onConfigChanged: _onConfigChanged,
                    maxZoom: _maxCameraZoomLevel,
                  ),
                ),
              ),
            ),
          Positioned(
            top: 40,
            right: 20,
            child: FloatingActionButton(
              mini: true,
              backgroundColor: Colors.black54,
              onPressed: _toggleConfigPanel,
              child: const Icon(Icons.settings, color: Colors.white),
            ),
          ),
          Positioned(
            bottom: 5,
            left: 0,
            right: 0,
            child: GestureDetector(
              onTap: _takePhoto,
              child: Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: Colors.blue, width: 3),
                ),
                child: const Icon(Icons.camera, size: 30, color: Colors.black),
              ),
            ),
          ),
        ],
      ),
    );
  }
}