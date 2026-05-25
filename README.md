# 宝宝喂养记录 App (Baby Feeding Tracker)

一个极简、高响应、深色模式优先的宝宝喂养记录应用，专为疲惫的父母在夜间单手操作设计。

## 功能特点

- **极简设计**: 黑色背景，高对比度，超大按钮
- **快速记录**: 1秒完成喂奶记录，适合凌晨单手操作
- **实时计时**: 点击开始喂奶，自动计时，点击结束保存
- **数据统计**: 显示今日喂奶次数、总时长、平均时长
- **时间线**: 清晰展示今日所有喂养记录
- **本地存储**: 使用Hive数据库，数据安全可靠

## 技术栈

- Flutter Stable 最新版
- Dart 3
- Riverpod (状态管理)
- Hive (本地数据库)
- Material 3
- GoRouter (路由管理)

## 项目结构

```
lib/
├── core/
│   ├── hive_init.dart      # Hive数据库初始化
│   └── theme.dart          # 深色主题配置
├── features/
│   └── feeding/
│       ├── model/
│       │   └── feed_record.dart      # 数据模型
│       ├── provider/
│       │   └── feeding_provider.dart # Riverpod状态管理
│       ├── repository/
│       │   └── feeding_repository.dart # 数据仓库
│       ├── screen/
│       │   └── feeding_screen.dart   # 主界面
│       └── widget/
│           └── timeline_widget.dart  # 时间线组件
├── shared/
└── main.dart               # 应用入口
```

## 安装步骤

1. **安装Flutter**: 确保已安装Flutter SDK
   ```bash
   flutter --version
   ```

2. **获取依赖**:
   ```bash
   flutter pub get
   ```

3. **生成Hive适配器**:
   ```bash
   flutter packages pub run build_runner build
   ```

4. **运行应用**:
   ```bash
   flutter run
   ```

## 使用说明

### 记录喂奶
1. 点击中央的"开始喂奶"按钮
2. 应用开始计时，按钮变为"结束喂奶"
3. 喂奶结束后，点击"结束喂奶"按钮
4. 记录自动保存到本地数据库

### 查看记录
- 顶部显示当前时间和日期
- 统计卡片显示今日喂奶次数、总时长、平均时长
- 底部时间线展示所有今日喂养记录

## 设计理念

### 夜间友好设计
- **黑色背景**: 减少夜间屏幕刺眼
- **超大按钮**: 方便单手操作，避免误触
- **高对比度**: 在昏暗环境下清晰可见
- **极简交互**: 减少操作步骤，1秒完成记录

### 父母场景优化
- **凌晨3点**: 用户疲惫时仍能轻松使用
- **单手操作**: 一只手抱宝宝，另一只手记录
- **快速反馈**: 即时显示计时和统计信息
- **无复杂动画**: 避免分散注意力

## 后续扩展计划

1. **睡眠追踪**: 记录宝宝睡眠时间和质量
2. **尿布记录**: 记录换尿布时间和类型
3. **AI日报**: 基于数据生成每日喂养报告
4. **桌面小部件**: 快速查看今日统计
5. **云同步**: 多设备数据同步
6. **提醒功能**: 喂养时间提醒
7. **生长曲线**: 记录体重身高变化
8. **多宝宝支持**: 支持多个宝宝记录

## 开发说明

### 代码生成
项目使用Hive需要生成适配器文件:
```bash
flutter packages pub run build_runner build --delete-conflicting-outputs
```

### 状态管理
使用Riverpod进行状态管理，避免setState:
- `feedingTimerProvider`: 管理喂奶计时状态
- `feedRecordsProvider`: 管理喂养记录流
- `todayStatsProvider`: 计算今日统计数据

### 数据持久化
使用Hive进行本地数据存储:
- 数据存储在`feed_records`盒子中
- 支持实时数据监听和更新
- 数据按时间倒序排列

## 贡献指南

1. Fork项目
2. 创建功能分支 (`git checkout -b feature/amazing-feature`)
3. 提交更改 (`git commit -m 'Add amazing feature'`)
4. 推送到分支 (`git push origin feature/amazing-feature`)
5. 打开Pull Request

## 许可证

本项目采用MIT许可证 - 查看 [LICENSE](LICENSE) 文件了解详情

## 联系方式

如有问题或建议，请通过以下方式联系:
- 提交Issue
- 发送邮件到开发者

---

**为所有疲惫的父母设计，让育儿记录变得更简单**