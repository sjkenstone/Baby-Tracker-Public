import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme.dart';
import 'core/hive_init.dart';
import 'features/feeding/screen/feeding_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  try {
    await HiveInit.init();
  } catch (e) {
    print('Hive初始化失败: $e');
    // 继续运行应用，使用内存存储
  }
  
  runApp(
    const ProviderScope(
      child: BabyFeedingTrackerApp(),
    ),
  );
}

class BabyFeedingTrackerApp extends ConsumerWidget {
  const BabyFeedingTrackerApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: '宝宝喂养记录',
      theme: AppTheme.darkTheme,
      home: const FeedingScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}