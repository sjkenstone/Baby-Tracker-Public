import 'dart:async';
import 'package:hive/hive.dart';

import '../model/feed_record.dart';
import '../../../core/hive_init.dart';

class FeedingRepository {
  late Box<FeedRecord> _box;
  final StreamController<List<FeedRecord>> _streamController = StreamController<List<FeedRecord>>.broadcast();
  bool _isInitialized = false;
  final Completer<void> _initializationCompleter = Completer<void>();

  Future<void> init() async {
    if (_isInitialized) return;
    
    try {
      // 确保Hive盒子已经打开
      _box = await Hive.openBox<FeedRecord>(HiveInit.feedRecordsBox);
      _isInitialized = true;
      _initializationCompleter.complete();
      
      // 初始化后立即发送当前数据
      _notifyListeners();
    } catch (e) {
      _initializationCompleter.completeError(e);
      rethrow;
    }
  }

  Future<void> _ensureInitialized() async {
    if (!_isInitialized) {
      await _initializationCompleter.future;
    }
  }

  Future<void> addRecord(FeedRecord record) async {
    await _ensureInitialized();
    await _box.put(record.id, record);
    _notifyListeners();
  }

  Future<List<FeedRecord>> getAllRecords() async {
    await _ensureInitialized();
    final records = _box.values.toList();
    records.sort((a, b) => b.startTime.compareTo(a.startTime));
    return records;
  }

  Stream<List<FeedRecord>> watchAllRecords() async* {
    // 等待初始化完成
    try {
      await _ensureInitialized();
    } catch (error) {
      print('Hive初始化失败: $error');
      yield [];
      return;
    }
    
    // 发送初始数据
    yield _box.values.toList();
    
    // 监听后续变化
    yield* _streamController.stream;
  }

  Future<void> deleteRecord(String id) async {
    await _ensureInitialized();
    await _box.delete(id);
    _notifyListeners();
  }

  Future<void> updateRecord(FeedRecord record) async {
    await _ensureInitialized();
    await _box.put(record.id, record);
    _notifyListeners();
  }

  Future<void> clearAllRecords() async {
    await _ensureInitialized();
    await _box.clear();
    _notifyListeners();
  }

  Future<List<FeedRecord>> getRecordsByDate(DateTime date) async {
    await _ensureInitialized();
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);
    
    final allRecords = await getAllRecords();
    return allRecords.where((record) {
      return record.startTime.isAfter(startOfDay) && 
             record.startTime.isBefore(endOfDay);
    }).toList();
  }

  Future<Map<DateTime, List<FeedRecord>>> getRecordsGroupedByDay() async {
    await _ensureInitialized();
    final grouped = <DateTime, List<FeedRecord>>{};
    final allRecords = await getAllRecords();
    
    for (final record in allRecords) {
      final day = DateTime(
        record.startTime.year,
        record.startTime.month,
        record.startTime.day,
      );
      
      if (!grouped.containsKey(day)) {
        grouped[day] = [];
      }
      grouped[day]!.add(record);
    }
    
    return grouped;
  }

  Future<int> getTotalRecordsCount() async {
    await _ensureInitialized();
    return _box.length;
  }

  Future<Duration> getTotalFeedingDuration() async {
    await _ensureInitialized();
    final allRecords = await getAllRecords();
    var totalDuration = Duration.zero;
    
    for (final record in allRecords) {
      totalDuration += record.duration;
    }
    
    return totalDuration;
  }

  Future<Duration> getTodayFeedingDuration() async {
    await _ensureInitialized();
    final today = DateTime.now();
    final todayRecords = await getRecordsByDate(today);
    var totalDuration = Duration.zero;
    
    for (final record in todayRecords) {
      totalDuration += record.duration;
    }
    
    return totalDuration;
  }

  void _notifyListeners() {
    try {
      final records = _box.values.toList();
      records.sort((a, b) => b.startTime.compareTo(a.startTime));
      _streamController.add(records);
    } catch (error) {
      print('通知监听器失败: $error');
      _streamController.add([]);
    }
  }

  void dispose() {
    _streamController.close();
  }
}
