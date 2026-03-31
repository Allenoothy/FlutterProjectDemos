import 'package:featured_camera/pages/camera_page.dart';
import 'package:featured_camera/pages/image_edit_page.dart';
import 'package:featured_camera/pages/index_page.dart';
import 'package:featured_camera/pages/setting_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'common/strings.dart';
import 'models/theme_config_model.dart';
import 'providers/theme_provider.dart';
import 'pages/splash_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.immersiveSticky,
  );
  runApp(
    ChangeNotifierProvider(
      create: (context) => ThemeProvider(),
      child: const FeaturedCameraApp(),
    ),
  );
}

class FeaturedCameraApp extends StatelessWidget {
  const FeaturedCameraApp({super.key});

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);

    return MaterialApp(
      title: CommonStrings.strAppName,
      debugShowCheckedModeBanner: false,
      themeMode: themeProvider.themeMode,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: const SplashPage(),
      initialRoute: RouteStrings.strApp,
      routes: {
        RouteStrings.strSplash: (context) => const SplashPage(),
        RouteStrings.strIndex: (context) => const IndexPage(),
        RouteStrings.strEdit: (context) => const ImageEditPage(),
        RouteStrings.strCamera: (context) => const CameraPage(),
        RouteStrings.strSetting: (context) => const SettingPage(),
      },
    );
  }
}
