// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';

import 'package:baby_feeding_tracker/main.dart';
import 'package:baby_feeding_tracker/core/hive_adapters.dart';
import 'package:baby_feeding_tracker/features/feeding/model/feed_record.dart';

void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('baby_tracker_test_');
    Hive.init(tempDir.path);

    if (!Hive.isAdapterRegistered(100)) {
      Hive.registerAdapter(DurationAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(FeedSideAdapter());
    }
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(FeedRecordAdapter());
    }
  });

  tearDownAll(() async {
    await Hive.close();
    await tempDir.delete(recursive: true);
  });

  testWidgets('App starts successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      const ProviderScope(
        child: BabyFeedingTrackerApp(),
      ),
    );

    // Verify that the app title is displayed
    expect(find.text('宝宝喂养记录'), findsOneWidget);
    
    // Verify that the main screen is displayed
    expect(find.text('今日记录'), findsOneWidget);
    expect(find.text('开始喂奶'), findsOneWidget);
  });
}
