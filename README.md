# FlutterProjectDemos

一个包含多个 Flutter 实战示例项目的集合仓库，旨在通过不同场景的 Demo 学习和实践 Flutter 跨平台开发技术，覆盖游戏、相机功能、基础业务应用等常见开发场景。


## 仓库结构

本仓库包含三个独立的 Flutter 示例项目，每个项目均可独立运行和调试。

```
FlutterProjectDemos/
├── canvas_tetris/       # 基于 Canvas 实现的俄罗斯方块游戏示例
├── featured_camera/     # 自定义相机功能示例（拍照、录像、参数调节）
├── todolist/            # 基础待办事项（TodoList）应用示例
└── README.md            # 仓库总说明文档
```

## 项目详情

| 项目名称 | 核心功能 | 学习重点 |
| :--- | :--- | :--- |
| **canvas_tetris** | 基于 Flutter CustomPaint + Canvas 实现俄罗斯方块游戏，包含游戏逻辑、碰撞检测、分数统计、游戏暂停/重启等核心玩法 | Flutter 画布绘制、自定义组件、动画控制、手势交互、游戏循环实现 |
| **featured_camera** | 封装相机原生能力，实现自定义相机界面、拍照/录像、相册访问、相机参数调节、图片/视频预览等 | Flutter 与原生交互、相机插件使用、权限管理、文件读写、多媒体处理 |
| **todolist** | 基础 Todo 管理，支持添加/删除/编辑待办、标记完成状态、按状态筛选、本地数据持久化等 | Flutter 基础组件、状态管理、本地存储、列表渲染与交互 |

---

## 环境要求

- Flutter SDK：3.0.0+（稳定版）
- Dart SDK：2.17.0+
- 开发工具：Android Studio / VS Code（需安装 Flutter 插件）
- 运行环境：
  - 移动端：Android 8.0+ / iOS 12.0+ 真机/模拟器
  - 桌面端：Windows 10+ / macOS 10.15+ / Linux（Ubuntu 20.04+）
  - 网页端：Chrome / Firefox / Edge 等现代浏览器

---

## 快速开始

### 1. 克隆仓库

```bash
git clone https://github.com/Allenoothy/FlutterProjectDemos.git
cd FlutterProjectDemos
```

### 2. 运行单个示例项目

以 `todolist` 为例，其他项目操作流程一致：

```bash
# 进入项目目录
cd todolist

# 获取项目依赖
flutter pub get

# 运行项目
flutter run
```

### 可选：指定运行平台

```bash
flutter run -d windows    # 运行到 Windows 桌面
flutter run -d chrome     # 运行到 Chrome 浏览器
flutter run -d android    # 运行到 Android 设备
flutter run -d ios        # 运行到 iOS 模拟器/真机（仅 macOS）
```

---

## 打包编译（可选）

```bash
# Android 打包
flutter build apk --release

# iOS 打包（需 macOS）
flutter build ios --release

# 网页端打包
flutter build web
```

---

## 开发与调试

- 每个项目均包含完整的 Flutter 工程结构，支持跨平台编译打包
- 代码遵循 Flutter 官方规范，内置 `analysis_options.yaml` 静态检查
- 可通过以下命令运行测试用例：

```bash
cd canvas_tetris
flutter test
```

---

## 贡献指南

1. Fork 本仓库
2. 创建特性分支：`git checkout -b feature/xxx`
3. 提交代码：`git commit -m 'feat: 完善 xxx 示例功能'`
4. 推送分支：`git push origin feature/xxx`
5. 提交 Pull Request

### 代码规范
- 遵循 Dart 官方代码规范（Effective Dart）
- 示例代码需添加清晰注释
- 提交信息遵循 Conventional Commits 规范

---

## 许可证

本仓库所有示例项目基于 **MIT License** 开源。

---

## 免责说明

本仓库仅作为 Flutter 学习示例使用，代码仅满足基础功能演示，未做生产环境级别的性能优化和安全校验；如需商用，请根据实际需求完善功能、补充异常处理和安全校验。
