# Android SDK环境配置脚本 - PowerShell版本
# 请以管理员身份运行此脚本

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "   Android SDK环境配置工具" -ForegroundColor Cyan
Write-Host "========================================" -ForegroundColor Cyan

# 设置Android SDK路径
$ANDROID_SDK_PATH = "E:\Gradspace\Android\Sdk"
$env:ANDROID_HOME = $ANDROID_SDK_PATH

Write-Host "设置ANDROID_HOME为: $env:ANDROID_HOME" -ForegroundColor Green

# 配置Flutter使用正确的Android SDK路径
Write-Host "配置Flutter Android SDK路径..." -ForegroundColor Yellow
& "$env:USERPROFILE\flutter_sdk\flutter\bin\flutter" config --android-sdk $ANDROID_SDK_PATH

# 将Android SDK工具添加到系统环境变量
Write-Host "更新系统环境变量..." -ForegroundColor Yellow

# 设置ANDROID_HOME系统变量
[Environment]::SetEnvironmentVariable("ANDROID_HOME", $ANDROID_SDK_PATH, "Machine")

# 更新PATH系统变量
$currentPath = [Environment]::GetEnvironmentVariable("PATH", "Machine")
$newToolsPath = "$ANDROID_SDK_PATH\tools"
$newPlatformToolsPath = "$ANDROID_SDK_PATH\platform-tools"

if (-not $currentPath.Contains($newToolsPath)) {
    $newPath = "$newToolsPath;$newPlatformToolsPath;$currentPath"
    [Environment]::SetEnvironmentVariable("PATH", $newPath, "Machine")
}

Write-Host ""
Write-Host "========================================" -ForegroundColor Cyan
Write-Host "    配置完成！" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "请按以下步骤操作：" -ForegroundColor Yellow
Write-Host "1. 打开Android Studio" -ForegroundColor White
Write-Host "2. 进入 Tools > SDK Manager" -ForegroundColor White
Write-Host "3. 在 'SDK Tools' 标签页中，勾选 'Android SDK Command-line Tools (latest)'" -ForegroundColor White
Write-Host "4. 点击 'Apply' 或 'OK' 安装" -ForegroundColor White
Write-Host "5. 重新打开命令行窗口" -ForegroundColor White
Write-Host "6. 运行: flutter doctor --android-licenses" -ForegroundColor White
Write-Host ""
Write-Host "按任意键继续..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")