# Flutter SDK 安装指南

由于Trae IDE环境限制，请按照以下步骤手动安装Flutter SDK：

## 步骤1：下载Flutter SDK

### 方法A：使用浏览器下载（推荐）
1. 访问Flutter官网：https://flutter.dev
2. 点击"Get started"
3. 选择Windows版本
4. 下载Flutter SDK压缩包（stable版本）

### 方法B：使用命令行下载（如果可用）
```bash
# 如果curl可用
curl -O https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.22.0-stable.zip

# 如果wget可用
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.22.0-stable.zip
```

## 步骤2：解压Flutter SDK

1. 将下载的压缩包解压到 `~/flutter_sdk` 目录
```bash
# 如果使用unzip
unzip flutter_windows_3.22.0-stable.zip -d ~/flutter_sdk

# 或者手动解压到 C:\Users\User\flutter_sdk
```

## 步骤3：配置环境变量

### 临时配置（当前会话有效）
```bash
export PATH="$PATH:$HOME/flutter_sdk/flutter/bin"
```

### 永久配置（添加到bash配置文件）
1. 编辑 `~/.bashrc` 或 `~/.bash_profile`
```bash
nano ~/.bashrc
```

2. 在文件末尾添加：
```bash
# Flutter SDK
export PATH="$PATH:$HOME/flutter_sdk/flutter/bin"
```

3. 使配置生效：
```bash
source ~/.bashrc
```

## 步骤4：验证安装

运行以下命令检查Flutter是否安装成功：
```bash
flutter --version
```

应该看到类似输出：
```
Flutter 3.22.0 • channel stable • https://github.com/flutter/flutter.git
Framework • revision 8dc6ab2d0a (2 weeks ago) • 2024-05-01 15:09:05 -0700
Engine • revision 8ae8e2d5b8
Tools • Dart 3.4.0 • DevTools 2.31.1
```

## 步骤5：运行Flutter doctor

检查开发环境完整性：
```bash
flutter doctor
```

这会检查：
- Flutter SDK状态
- Android工具链
- Android Studio/IntelliJ IDEA
- Connected devices

## 步骤6：安装项目依赖

进入项目目录并安装依赖：
```bash
cd e:/Gradspace/BabyTracker
flutter pub get
```

## 步骤7：生成Hive适配器

运行build_runner生成Hive适配器：
```bash
flutter packages pub run build_runner build --delete-conflicting-outputs
```

## 步骤8：运行应用

连接Android设备或启动模拟器，然后运行：
```bash
flutter run
```

## 常见问题解决

### 1. Flutter命令未找到
确保PATH配置正确，并重新打开终端。

### 2. Android环境未配置
对于MVP阶段，可以暂时跳过Android环境，使用web运行：
```bash
flutter run -d chrome
```

### 3. 网络问题
如果下载慢，可以使用国内镜像：
```bash
# 设置国内镜像
export PUB_HOSTED_URL=https://pub.flutter-io.cn
export FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn
```

### 4. 权限问题
确保有足够的权限解压和写入文件。

## 备选方案：使用Flutter Web

如果Android环境配置困难，可以先使用Flutter Web开发：
```bash
# 启用web支持
flutter config --enable-web

# 运行web版本
flutter run -d chrome
```

## 下一步

安装完成后，您可以：
1. 运行 `flutter doctor` 检查环境
2. 运行 `flutter pub get` 安装项目依赖
3. 运行 `flutter run` 启动应用
4. 开始开发宝宝喂养记录功能