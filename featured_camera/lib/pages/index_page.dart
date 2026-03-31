import 'package:featured_camera/pages/camera_page.dart';
import 'package:featured_camera/pages/image_edit_page.dart';
import 'package:featured_camera/pages/setting_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../common/strings.dart';

class IndexPage extends StatefulWidget {
  const IndexPage({super.key});

  @override
  State<StatefulWidget> createState() => _IndexPageState();
}

class _IndexPageState extends State<IndexPage> with SingleTickerProviderStateMixin {
  int _currentIndex = 0;
  final List<Widget> _pages = [
    const ImageEditPage(),
    const CameraPage(),
    const SettingPage(),
  ];
  final List<NavigationDestination> _items = const [
    NavigationDestination(
      icon: Icon(Icons.photo_library),
      label: CommonStrings.strEdit,
    ),
    NavigationDestination(
      icon: Icon(Icons.camera_alt),
      label: CommonStrings.strTakePhoto,
    ),
    NavigationDestination(
      icon: Icon(Icons.settings),
      label: CommonStrings.strSetting,
    ),
  ];

  late AnimationController _animationController;
  late Animation<double> _opacityAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 240),
    );
    _opacityAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );

    _onPageSelected(_currentIndex);
  }

  @override
  Widget build(BuildContext context) {
    // final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: FadeTransition(
        opacity: _opacityAnimation,
        child: SizeTransition(
          sizeFactor: _opacityAnimation,
          axisAlignment: 1.0,
          child: NavigationBar(
            backgroundColor: Theme.of(context).navigationBarTheme.backgroundColor,
            selectedIndex: _currentIndex,
            onDestinationSelected: _onPageSelected,
            destinations: _items,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onPageSelected(int index) {
    setState(() => _currentIndex = index);
    int takePhotoIndex = _items.indexWhere((item) => item.label == CommonStrings.strTakePhoto);

    if (index == takePhotoIndex) {
      _animationController.reverse();
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    } else {
      _animationController.forward();
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);

      // SystemChrome.setSystemUIOverlayStyle(
      //   SystemUiOverlayStyle(
      //     statusBarColor: Colors.transparent,
      //     statusBarBrightness: Theme.of(context).brightness == Brightness.dark
      //         ? Brightness.dark
      //         : Brightness.light,
      //     systemNavigationBarColor: Theme.of(context).navigationBarTheme.backgroundColor,
      //     systemNavigationBarIconBrightness:
      //     Theme.of(context).brightness == Brightness.dark
      //         ? Brightness.light
      //         : Brightness.dark,
      //   ),
      // );
    }
  }
}