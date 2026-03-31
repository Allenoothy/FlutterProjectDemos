import 'package:flutter/material.dart';

class ThemeProvider with ChangeNotifier {
  // 默认跟随系统
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  // 更新主题模式
  void setThemeMode(ThemeMode mode) {
    _themeMode = mode;
    notifyListeners(); // 通知所有监听者更新
  }
}