import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/feed_record.dart';
import '../repository/feeding_repository.dart';

final feedingRepositoryProvider = Provider<FeedingRepository>((ref) {
  final repository = FeedingRepository();
  // 异步初始化Repository，但不等待完成
  // 这样应用可以立即启动，数据会在初始化完成后加载
  repository.init().catchError((error) {
    print('Repository初始化失败: $error');
  });
  return repository;
});

final feedRecordsProvider = StreamProvider<List<FeedRecord>>((ref) {
  final repository = ref.watch(feedingRepositoryProvider);
  return repository.watchAllRecords();
});

final lastFeedRecordProvider = Provider<AsyncValue<FeedRecord?>>((ref) {
  final asyncRecords = ref.watch(feedRecordsProvider);
  return asyncRecords.whenData((records) {
    if (records.isEmpty) return null;

    return records.reduce((a, b) {
      final aTime = a.endTime;
      final bTime = b.endTime;
      return aTime.isAfter(bTime) ? a : b;
    });
  });
});

final reminderNowProvider = StreamProvider<DateTime>((ref) async* {
  yield DateTime.now();
  yield* Stream<DateTime>.periodic(
    const Duration(minutes: 1),
    (_) => DateTime.now(),
  );
});

final feedingReminderProvider = Provider<FeedingReminderState>((ref) {
  final lastRecord = ref.watch(lastFeedRecordProvider).value;

  if (lastRecord == null) {
    return FeedingReminderState.noRecords();
  }

  final now = ref.watch(reminderNowProvider).value ?? DateTime.now();
  final timeSinceLastFeeding = now.difference(lastRecord.endTime);

  if (timeSinceLastFeeding.isNegative) {
    return FeedingReminderState.normal();
  }

  if (timeSinceLastFeeding < const Duration(hours: 3)) {
    return FeedingReminderState.normal();
  }

  if (timeSinceLastFeeding < const Duration(hours: 4)) {
    return FeedingReminderState.warning();
  }

  return FeedingReminderState.alert();
});

sealed class FeedingReminderState {
  const FeedingReminderState();
  
  factory FeedingReminderState.noRecords() => const FeedingReminderStateNoRecords();
  
  factory FeedingReminderState.normal() => const FeedingReminderStateNormal();
  
  factory FeedingReminderState.warning() => const FeedingReminderStateWarning();
  
  factory FeedingReminderState.alert() => const FeedingReminderStateAlert();
}

class FeedingReminderStateNoRecords extends FeedingReminderState {
  const FeedingReminderStateNoRecords();
}

class FeedingReminderStateNormal extends FeedingReminderState {
  const FeedingReminderStateNormal();
}

class FeedingReminderStateWarning extends FeedingReminderState {
  const FeedingReminderStateWarning();
}

class FeedingReminderStateAlert extends FeedingReminderState {
  const FeedingReminderStateAlert();
}

final todayStatsProvider = Provider<Map<String, dynamic>>((ref) {
  final records = ref.watch(feedRecordsProvider).value ?? [];
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));

  final todayRecords = records.where((record) {
    final start = record.startTime;
    return (start.isAtSameMomentAs(today) || start.isAfter(today)) &&
        start.isBefore(tomorrow);
  }).toList();

  final totalCount = todayRecords.length;
  final totalDuration = todayRecords.fold(
    Duration.zero,
    (sum, record) => sum + record.duration,
  );

  return {
    'count': totalCount,
    'totalDuration': totalDuration,
    'averageDuration': totalCount > 0 
      ? Duration(seconds: totalDuration.inSeconds ~/ totalCount)
      : Duration.zero,
  };
});

class FeedingIntervalInsight {
  final Duration? latestInterval;
  final Duration? todayAverageInterval;

  const FeedingIntervalInsight({
    required this.latestInterval,
    required this.todayAverageInterval,
  });
}

final feedingIntervalInsightProvider = Provider<FeedingIntervalInsight>((ref) {
  final records = ref.watch(feedRecordsProvider).value ?? [];
  if (records.isEmpty) {
    return const FeedingIntervalInsight(
      latestInterval: null,
      todayAverageInterval: null,
    );
  }

  final sortedAll = [...records]..sort((a, b) => a.startTime.compareTo(b.startTime));

  Duration? latestInterval;
  if (sortedAll.length >= 2) {
    final last = sortedAll[sortedAll.length - 1];
    final prev = sortedAll[sortedAll.length - 2];
    final diff = last.startTime.difference(prev.endTime);
    if (!diff.isNegative) {
      latestInterval = diff;
    }
  }

  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);
  final tomorrow = today.add(const Duration(days: 1));

  final todayRecords = sortedAll.where((record) {
    final start = record.startTime;
    return (start.isAtSameMomentAs(today) || start.isAfter(today)) && start.isBefore(tomorrow);
  }).toList(growable: false);

  Duration? todayAvg;
  if (todayRecords.length >= 2) {
    var sumSeconds = 0;
    var count = 0;
    for (var i = 1; i < todayRecords.length; i += 1) {
      final current = todayRecords[i];
      final previous = todayRecords[i - 1];
      final interval = current.startTime.difference(previous.endTime);
      if (interval.isNegative) continue;
      sumSeconds += interval.inSeconds;
      count += 1;
    }
    if (count > 0) {
      todayAvg = Duration(seconds: sumSeconds ~/ count);
    }
  }

  return FeedingIntervalInsight(
    latestInterval: latestInterval,
    todayAverageInterval: todayAvg,
  );
});

class DailyFeedingStat {
  final DateTime day;
  final int count;
  final Duration totalDuration;

  const DailyFeedingStat({
    required this.day,
    required this.count,
    required this.totalDuration,
  });
}

final sevenDayStatsProvider = Provider<List<DailyFeedingStat>>((ref) {
  final records = ref.watch(feedRecordsProvider).value ?? [];
  final now = DateTime.now();
  final today = DateTime(now.year, now.month, now.day);

  final days = List<DateTime>.generate(
    7,
    (index) => today.subtract(Duration(days: 6 - index)),
  );

  return days.map((day) {
    final nextDay = day.add(const Duration(days: 1));
    final dayRecords = records.where((record) {
      final start = record.startTime;
      return (start.isAtSameMomentAs(day) || start.isAfter(day)) &&
          start.isBefore(nextDay);
    }).toList();

    final totalDuration = dayRecords.fold(
      Duration.zero,
      (sum, record) => sum + record.duration,
    );

    return DailyFeedingStat(
      day: day,
      count: dayRecords.length,
      totalDuration: totalDuration,
    );
  }).toList(growable: false);
});

class FeedingTimerNotifier extends Notifier<FeedingTimerState> {
  Timer? _timer;
  Duration _elapsedTime = Duration.zero;
  DateTime? _pendingEndTime;

  @override
  FeedingTimerState build() {
    return FeedingTimerState.idle();
  }

  void startFeeding() {
    final startTime = DateTime.now();
    state = FeedingTimerState.feeding(startTime: startTime);
    _elapsedTime = Duration.zero;
    _pendingEndTime = null;
    
    // 启动计时器，每秒更新一次
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateElapsedTime();
    });
  }

  void prepareStop() {
    final currentState = state;
    if (currentState is! FeedingTimerStateFeeding) return;
    if (_pendingEndTime != null) return;

    _pendingEndTime = DateTime.now();
    _elapsedTime = _pendingEndTime!.difference(currentState.startTime);
    _timer?.cancel();
    _timer = null;
    ref.notifyListeners();
  }

  void resumeAfterStopCanceled() {
    final currentState = state;
    if (currentState is! FeedingTimerStateFeeding) return;
    if (_pendingEndTime == null) return;

    _pendingEndTime = null;
    _elapsedTime = DateTime.now().difference(currentState.startTime);
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateElapsedTime();
    });
    ref.notifyListeners();
  }

  void stopFeeding() async {
    final currentState = state;
    if (currentState is FeedingTimerStateFeeding) {
      final endTime = DateTime.now();
      final record = FeedRecord.createManual(
        startTime: currentState.startTime,
        endTime: endTime,
      );

      final repository = ref.read(feedingRepositoryProvider);
      await repository.addRecord(record);

      _timer?.cancel();
      _timer = null;
      _pendingEndTime = null;
      state = FeedingTimerState.idle();
    }
  }

  Future<void> stopFeedingWithMeta({
    required String feedingType,
    String? notes,
  }) async {
    final currentState = state;
    if (currentState is! FeedingTimerStateFeeding) return;

    final endTime = _pendingEndTime ?? DateTime.now();
    final record = FeedRecord.createManual(
      startTime: currentState.startTime,
      endTime: endTime,
      feedingType: feedingType,
      notes: (notes != null && notes.trim().isEmpty) ? null : notes?.trim(),
    );

    final repository = ref.read(feedingRepositoryProvider);
    await repository.addRecord(record);

    _timer?.cancel();
    _timer = null;
    _pendingEndTime = null;
    state = FeedingTimerState.idle();
  }

  void cancelFeeding() {
    _timer?.cancel();
    _timer = null;
    _pendingEndTime = null;
    state = FeedingTimerState.idle();
  }

  Duration get elapsedTime {
    return _elapsedTime;
  }

  String get formattedElapsedTime {
    final minutes = _elapsedTime.inMinutes;
    final seconds = _elapsedTime.inSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _updateElapsedTime() {
    final currentState = state;
    if (currentState is FeedingTimerStateFeeding) {
      _elapsedTime = DateTime.now().difference(currentState.startTime);
      // 通知监听器更新
      ref.notifyListeners();
    }
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}

final feedingTimerProvider = NotifierProvider<FeedingTimerNotifier, FeedingTimerState>(
  FeedingTimerNotifier.new,
);

sealed class FeedingTimerState {
  const FeedingTimerState();
  
  factory FeedingTimerState.idle() => const FeedingTimerStateIdle();
  
  factory FeedingTimerState.feeding({required DateTime startTime}) => 
    FeedingTimerStateFeeding(startTime: startTime);
}

class FeedingTimerStateIdle extends FeedingTimerState {
  const FeedingTimerStateIdle();
}

class FeedingTimerStateFeeding extends FeedingTimerState {
  final DateTime startTime;

  const FeedingTimerStateFeeding({required this.startTime});
}
