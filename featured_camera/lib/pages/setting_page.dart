import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:featured_camera/models/watermark_model.dart';
import 'package:featured_camera/utils/watermark_utils.dart';
import 'package:featured_camera/providers/theme_provider.dart';

class SettingPage extends StatefulWidget {
  const SettingPage({super.key});

  @override
  State<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends State<SettingPage> {
  // 相机分辨率选项
  ResolutionPreset _selectedResolution = ResolutionPreset.high;
  // 水印默认配置
  WatermarkModel _watermark = WatermarkUtils.defaultWatermark();

  // 主题模式列表
  final List<Map<String, dynamic>> _themeOptions = [
    {'name': '跟随系统', 'mode': ThemeMode.system},
    {'name': '浅色模式', 'mode': ThemeMode.light},
    {'name': '深色模式', 'mode': ThemeMode.dark},
  ];

  // 分辨率列表
  final List<Map<String, dynamic>> _resolutionOptions = [
    {'name': '低分辨率', 'mode': ResolutionPreset.low},
    {'name': '中分辨率', 'mode': ResolutionPreset.medium},
    {'name': '高分辨率', 'mode': ResolutionPreset.high},
    {'name': '超高分辨率', 'mode': ResolutionPreset.ultraHigh},
  ];

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('应用设置'),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // 主题设置区域
          _buildSettingSection(
            title: '应用主题',
            child: Column(
              children: _themeOptions.map((option) {
                return RadioListTile<ThemeMode>(
                  title: Text(option['name']),
                  value: option['mode'],
                  groupValue: themeProvider.themeMode,
                  onChanged: (ThemeMode? value) {
                    if (value != null) {
                      themeProvider.setThemeMode(value);
                    }
                  },
                );
              }).toList(),
            ),
          ),

          const Divider(height: 32, thickness: 1),

          // 相机参数设置区域
          _buildSettingSection(
            title: '相机参数',
            child: Column(
              children: _resolutionOptions.map((option) {
                return RadioListTile<ResolutionPreset>(
                  title: Text(option['name']),
                  value: option['mode'],
                  groupValue: _selectedResolution,
                  onChanged: (ResolutionPreset? value) {
                    setState(() {
                      _selectedResolution = value!;
                    });
                  },
                );
              }).toList(),
            ),
          ),

          const Divider(height: 32, thickness: 1),

          // 水印默认配置区域
          _buildSettingSection(
            title: '默认水印配置',
            child: Column(
              children: [
                TextField(
                  decoration: const InputDecoration(
                    labelText: '水印内容',
                    hintText: '输入默认水印文字',
                  ),
                  controller: TextEditingController(text: _watermark.content),
                  onChanged: (value) {
                    setState(() {
                      _watermark = _watermark.copyWith(content: value);
                    });
                  },
                ),
                const SizedBox(height: 16),
                Slider(
                  value: _watermark.opacity,
                  min: 0.1,
                  max: 1.0,
                  divisions: 9,
                  label: '透明度 ${_watermark.opacity.toStringAsFixed(1)}',
                  onChanged: (value) {
                    setState(() {
                      _watermark = _watermark.copyWith(opacity: value);
                    });
                  },
                ),
                const SizedBox(height: 16),
                Slider(
                  value: _watermark.fontSize,
                  min: 12,
                  max: 30,
                  divisions: 18,
                  label: '字体大小 ${_watermark.fontSize.toInt()}',
                  onChanged: (value) {
                    setState(() {
                      _watermark = _watermark.copyWith(fontSize: value);
                    });
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 保存设置按钮
          ElevatedButton(
            onPressed: () {
              _saveSettings();
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('设置已保存')),
              );
            },
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            child: const Text(
              '保存设置',
              style: TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  // 构建设置分组组件
  Widget _buildSettingSection({required String title, required Widget child}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).primaryColor,
          ),
        ),
        const SizedBox(height: 8),
        Card(
          elevation: 2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: child,
          ),
        ),
      ],
    );
  }

  // 保存设置到本地存储
  Future<void> _saveSettings() async {
    // 可后续加本地存储
  }
}