#!/bin/bash

echo "开始安装Flutter SDK..."

# 检查是否已安装Flutter
if command -v flutter &> /dev/null; then
    echo "Flutter已安装，版本信息："
    flutter --version
    exit 0
fi

# 创建安装目录
FLUTTER_DIR="$HOME/flutter_sdk"
mkdir -p "$FLUTTER_DIR"

echo "安装目录: $FLUTTER_DIR"

# 检查可用的下载工具
if command -v curl &> /dev/null; then
    DOWNLOAD_CMD="curl -L -o flutter_sdk.zip"
    echo "使用curl下载..."
elif command -v wget &> /dev/null; then
    DOWNLOAD_CMD="wget -O flutter_sdk.zip"
    echo "使用wget下载..."
else
    echo "错误：未找到curl或wget，请手动下载Flutter SDK"
    echo "请访问：https://flutter.dev/docs/get-started/install/windows"
    echo "下载后解压到: $FLUTTER_DIR"
    exit 1
fi

# Flutter SDK下载URL（稳定版）
FLUTTER_URL="https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.22.0-stable.zip"

echo "正在下载Flutter SDK..."
$DOWNLOAD_CMD "$FLUTTER_URL"

if [ $? -ne 0 ]; then
    echo "下载失败，尝试备用URL..."
    # 备用URL
    FLUTTER_URL="https://storage.flutter-io.cn/flutter_infra_release/releases/stable/windows/flutter_windows_3.22.0-stable.zip"
    $DOWNLOAD_CMD "$FLUTTER_URL"
    
    if [ $? -ne 0 ]; then
        echo "下载失败，请手动下载："
        echo "1. 访问 https://flutter.dev"
        echo "2. 下载Windows版本"
        echo "3. 解压到 $FLUTTER_DIR"
        exit 1
    fi
fi

echo "下载完成，正在解压..."

# 检查解压工具
if command -v unzip &> /dev/null; then
    unzip -q flutter_sdk.zip -d "$FLUTTER_DIR"
    rm flutter_sdk.zip
elif command -v bsdtar &> /dev/null; then
    bsdtar -xf flutter_sdk.zip -C "$FLUTTER_DIR"
    rm flutter_sdk.zip
else
    echo "未找到解压工具，请手动解压flutter_sdk.zip到 $FLUTTER_DIR"
    exit 1
fi

echo "解压完成"

# 配置环境变量
echo "配置环境变量..."

# 检查bash配置文件
BASH_PROFILE="$HOME/.bashrc"
if [ ! -f "$BASH_PROFILE" ]; then
    BASH_PROFILE="$HOME/.bash_profile"
fi

# 添加Flutter到PATH
FLUTTER_PATH="$FLUTTER_DIR/flutter/bin"
if ! grep -q "flutter/bin" "$BASH_PROFILE" 2>/dev/null; then
    echo "" >> "$BASH_PROFILE"
    echo "# Flutter SDK" >> "$BASH_PROFILE"
    echo "export PATH=\"\$PATH:$FLUTTER_PATH\"" >> "$BASH_PROFILE"
    echo "已添加到 $BASH_PROFILE"
else
    echo "Flutter PATH已配置"
fi

# 立即生效
export PATH="$PATH:$FLUTTER_PATH"

echo "安装完成！请执行以下步骤："
echo ""
echo "1. 重新打开终端或运行: source $BASH_PROFILE"
echo "2. 验证安装: flutter --version"
echo "3. 运行Flutter doctor检查环境: flutter doctor"
echo "4. 进入项目目录: cd e:/Gradspace/BabyTracker"
echo "5. 安装依赖: flutter pub get"
echo "6. 生成Hive适配器: flutter packages pub run build_runner build"
echo "7. 运行应用: flutter run"

# 显示当前PATH中的Flutter
if command -v flutter &> /dev/null; then
    echo ""
    echo "Flutter命令已可用！"
    flutter --version
else
    echo ""
    echo "注意：需要重新打开终端或运行 'source $BASH_PROFILE'"
fi