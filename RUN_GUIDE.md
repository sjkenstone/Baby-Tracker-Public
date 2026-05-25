# 宝宝喂养记录App运行指南

## 环境状态

✅ **Flutter SDK已安装**: 位于 `~/flutter_sdk/flutter/`

## 运行选项

### 选项1：使用Flutter Web（推荐，无需Android环境）
```bash
# 启用web支持
~/flutter_sdk/flutter/bin/flutter config --enable-web

# 安装项目依赖
~/flutter_sdk/flutter/bin/flutter pub get

# 生成Hive适配器
~/flutter_sdk/flutter/bin/flutter packages pub run build_runner build --delete-conflicting-outputs

# 运行web版本
~/flutter_sdk/flutter/bin/flutter run -d chrome
```

### 选项2：配置Android环境（如需真机测试）

#### 步骤1：安装Android Studio
1. 下载Android Studio：https://developer.android.com/studio
2. 安装时选择"Standard"安装
3. 安装Android SDK和工具

#### 步骤2：配置环境变量
```bash
# 编辑bash配置文件
nano ~/.bash_profile

# 添加Android SDK路径（根据实际安装位置）
export ANDROID_HOME="$HOME/AppData/Local/Android/Sdk"
export PATH="$PATH:$ANDROID_HOME/tools"
export PATH="$PATH:$ANDROID_HOME/platform-tools"
```

#### 步骤3：接受Android许可证
```bash
~/flutter_sdk/flutter/bin/flutter doctor --android-licenses
```

#### 步骤4：运行Flutter doctor检查
```bash
~/flutter_sdk/flutter/bin/flutter doctor
```

### 选项3：使用现有终端配置

如果您想在当前终端中使用`flutter`命令而不需要完整路径，请运行：

```bash
# 临时添加到PATH
export PATH="$PATH:$HOME/flutter_sdk/flutter/bin"

# 验证
flutter --version
```

## 项目结构说明

```
lib/
├── core/
│   ├── hive_init.dart      # Hive数据库初始化
│   └── theme.dart          # 深色主题配置
├── features/
│   └── feeding/            # 喂养功能模块
│       ├── model/          # 数据模型
│       ├── provider/       # Riverpod状态管理
│       ├── repository/     # 数据仓库
│       ├── screen/         # 界面
│       └── widget/         # 组件
└── main.dart               # 应用入口
```

## 快速启动脚本

创建一个快速启动脚本 `run_app.sh`：

```bash
#!/bin/bash
export PATH="$PATH:$HOME/flutter_sdk/flutter/bin"
flutter config --enable-web
flutter pub get
flutter packages pub run build_runner build --delete-conflicting-outputs
flutter run -d chrome
```

运行：
```bash
chmod +x run_app.sh
./run_app.sh
```

## 开发工作流

1. **代码修改**: 编辑lib目录下的文件
2. **热重载**: 在运行的应用中按`r`键
3. **热重启**: 在运行的应用中按`R`键
4. **停止应用**: 按`q`键或`Ctrl+C`

## 测试功能

### 1. 验证Flutter安装
```bash
~/flutter_sdk/flutter/bin/flutter --version
```

### 2. 检查项目依赖
```bash
~/flutter_sdk/flutter/bin/flutter pub get
```

### 3. 生成Hive适配器
```bash
~/flutter_sdk/flutter/bin/flutter packages pub run build_runner build
```

### 4. 运行应用
```bash
# Web版本
~/flutter_sdk/flutter/bin/flutter run -d chrome

# 如果有Android设备
~/flutter_sdk/flutter/bin/flutter run
```

## 故障排除

### 问题1：Flutter命令未找到
**解决**: 使用完整路径或添加到PATH
```bash
# 方法1：使用完整路径
~/flutter_sdk/flutter/bin/flutter --version

# 方法2：临时添加到PATH
export PATH="$PATH:$HOME/flutter_sdk/flutter/bin"
```

### 问题2：build_runner失败
**解决**: 清理并重新生成
```bash
flutter packages pub run build_runner clean
flutter packages pub run build_runner build --delete-conflicting-outputs
```

### 问题3：Web运行失败
**解决**: 确保web支持已启用
```bash
flutter config --enable-web
flutter clean
flutter pub get
```

### 问题4：Hive适配器未生成
**解决**: 检查build.yaml配置
```bash
# 确保build.yaml存在
ls -la build.yaml

# 重新生成
flutter packages pub run build_runner build
```

## 下一步

1. 运行 `~/flutter_sdk/flutter/bin/flutter --version` 确认安装
2. 运行 `~/flutter_sdk/flutter/bin/flutter pub get` 安装依赖
3. 运行 `~/flutter_sdk/flutter/bin/flutter packages pub run build_runner build` 生成Hive适配器
4. 运行 `~/flutter_sdk/flutter/bin/flutter run -d chrome` 启动应用

## 注意事项

- 首次运行可能需要较长时间下载依赖
- Web版本功能完整，适合开发和测试
- 如需真机测试，需要配置Android环境
- 所有Flutter命令都需要使用完整路径或配置PATH环境变量