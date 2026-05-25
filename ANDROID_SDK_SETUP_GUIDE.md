# Android SDK 配置指南

## 问题描述
Flutter 无法找到 Android SDK，显示错误：
```
[X] Android toolchain - develop for Android devices
     X Unable to locate Android SDK.
```

## 解决方案

### 步骤 1: 验证 Android SDK 路径
您的 Android SDK 已安装在：`E:\Gradspace\Android\Sdk`

### 步骤 2: 配置环境变量（已自动完成）
我已经为您创建了配置脚本：
- `setup_android_env.bat` - Windows批处理脚本
- `setup_android_env.ps1` - PowerShell脚本

**以管理员身份运行其中一个脚本**来设置环境变量。

### 步骤 3: 安装缺失的 Android SDK 组件

#### 方法 A: 使用 Android Studio（推荐）
1. 打开 Android Studio
2. 进入 **Tools > SDK Manager**
3. 在 **SDK Tools** 标签页中：
   - 勾选 **"Android SDK Command-line Tools (latest)"**
   - 点击 **"Apply"** 或 **"OK"** 安装
4. 等待安装完成

#### 方法 B: 使用命令行（如果sdkmanager可用）
```bash
# 设置环境变量
export ANDROID_HOME="E:\Gradspace\Android\Sdk"
export PATH="$ANDROID_HOME/cmdline-tools/latest/bin:$PATH"

# 安装cmdline-tools
sdkmanager "cmdline-tools;latest"
```

### 步骤 4: 接受 Android 许可证
安装完成后，运行以下命令接受所有Android SDK许可证：

```bash
flutter doctor --android-licenses
```

在提示时，按 `y` 接受所有许可证。

### 步骤 5: 验证配置
运行以下命令验证所有配置是否正确：

```bash
flutter doctor
```

应该看到类似以下输出（没有Android相关的错误）：
```
[✓] Flutter (Channel stable, 3.22.0, ...)
[✓] Android toolchain - develop for Android devices (Android SDK version ...)
[✓] Chrome - develop for the web
...
```

## 故障排除

### 如果仍然找不到 Android SDK
1. **重启命令行窗口**：环境变量更改后需要重启
2. **检查环境变量**：
   ```bash
   echo %ANDROID_HOME%  # Windows CMD
   echo $ANDROID_HOME   # PowerShell/Bash
   ```
3. **手动设置Flutter配置**：
   ```bash
   flutter config --android-sdk "E:\Gradspace\Android\Sdk"
   ```

### 如果 sdkmanager 命令不存在
1. 确保已通过Android Studio安装了cmdline-tools
2. 检查目录是否存在：`E:\Gradspace\Android\Sdk\cmdline-tools\latest\bin\`
3. 如果目录存在，手动添加到PATH：
   ```bash
   export PATH="E:\Gradspace\Android\Sdk\cmdline-tools\latest\bin:$PATH"
   ```

## 验证应用可以运行
配置完成后，您可以运行应用：

```bash
# 在Edge浏览器中运行
flutter run -d edge

# 如果连接了Android设备
flutter run -d android
```

## 后续步骤
1. 考虑安装Android模拟器进行测试
2. 配置Android设备开发者选项和USB调试
3. 测试应用在Android设备上的运行效果