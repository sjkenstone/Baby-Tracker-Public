@echo off
REM Android SDK环境配置脚本
REM 请以管理员身份运行此脚本

echo ========================================
echo    Android SDK环境配置工具
echo ========================================

REM 设置Android SDK路径
set ANDROID_SDK_PATH=E:\Gradspace\Android\Sdk
set ANDROID_HOME=%ANDROID_SDK_PATH%

echo 设置ANDROID_HOME为: %ANDROID_HOME%

REM 配置Flutter使用正确的Android SDK路径
echo 配置Flutter Android SDK路径...
flutter config --android-sdk "%ANDROID_SDK_PATH%"

REM 将Android SDK工具添加到PATH
echo 更新系统PATH环境变量...
setx ANDROID_HOME "%ANDROID_SDK_PATH%" /M
setx PATH "%ANDROID_SDK_PATH%\platform-tools;%ANDROID_SDK_PATH%\tools;%PATH%" /M

echo.
echo ========================================
echo    配置完成！
echo ========================================
echo.
echo 请按以下步骤操作：
echo 1. 打开Android Studio
echo 2. 进入 Tools > SDK Manager
echo 3. 安装 "Android SDK Command-line Tools"
echo 4. 重新打开命令行窗口
echo 5. 运行: flutter doctor --android-licenses
echo.
pause