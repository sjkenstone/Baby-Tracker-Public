import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart' as path_provider;

import '../features/feeding/model/feed_record.dart';
import '../features/sleep/model/sleep_record.dart';
import 'hive_adapters.dart';

class HiveInit {
  static const String feedRecordsBox = 'feed_records';
  static const String sleepRecordsBox = 'sleep_records';

  static Future<void> init() async {
    await Hive.initFlutter();
    
    if (!Hive.isAdapterRegistered(100)) {
      Hive.registerAdapter(DurationAdapter());
    }

    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(FeedSideAdapter());
    }

    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(FeedRecordAdapter());
    }

    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(SleepRecordAdapter());
    }
    
    // 注意：这里不打开盒子，让Repository在需要时自己打开
    // 这样可以避免在应用启动时阻塞
  }

  static Future<void> clearAllData() async {
    final box = Hive.box<FeedRecord>(feedRecordsBox);
    await box.clear();
  }

  static Future<String> getDatabasePath() async {
    final appDir = await path_provider.getApplicationDocumentsDirectory();
    return '${appDir.path}/baby_feeding_tracker.hive';
  }
}
