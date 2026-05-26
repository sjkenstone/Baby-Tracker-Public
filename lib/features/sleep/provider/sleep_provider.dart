import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../feeding/provider/feeding_provider.dart';
import '../model/sleep_record.dart';
import '../repository/sleep_repository.dart';

final sleepRepositoryProvider = Provider<SleepRepository>((ref) {
  final repository = SleepRepository();
  repository.init().catchError((_) {});
  return repository;
});

final sleepRecordsProvider = StreamProvider<List<SleepRecord>>((ref) {
  final repository = ref.watch(sleepRepositoryProvider);
  return repository.watchAllRecords();
});

class SleepTimerNotifier extends Notifier<SleepTimerState> {
  Timer? _timer;
  Duration _elapsedTime = Duration.zero;

  @override
  SleepTimerState build() {
    return SleepTimerState.idle();
  }

  bool startSleep() {
    final feedingState = ref.read(feedingTimerProvider);
    if (feedingState is FeedingTimerStateFeeding) {
      return false;
    }

    final current = state;
    if (current is SleepTimerStateSleeping) {
      return true;
    }

    final startTime = DateTime.now();
    state = SleepTimerState.sleeping(startTime: startTime);
    _elapsedTime = Duration.zero;

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      _updateElapsedTime();
    });
    return true;
  }

  Future<void> stopSleep() async {
    final current = state;
    if (current is! SleepTimerStateSleeping) return;

    final endTime = DateTime.now();
    final record = SleepRecord.create(
      startTime: current.startTime,
      endTime: endTime,
    );

    final repository = ref.read(sleepRepositoryProvider);
    await repository.addRecord(record);

    _timer?.cancel();
    _timer = null;
    _elapsedTime = Duration.zero;
    state = SleepTimerState.idle();
  }

  Duration get elapsedTime => _elapsedTime;

  String get formattedElapsedTime {
    final totalSeconds = _elapsedTime.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  void _updateElapsedTime() {
    final current = state;
    if (current is SleepTimerStateSleeping) {
      _elapsedTime = DateTime.now().difference(current.startTime);
      ref.notifyListeners();
    }
  }

  void dispose() {
    _timer?.cancel();
    _timer = null;
  }
}

final sleepTimerProvider = NotifierProvider<SleepTimerNotifier, SleepTimerState>(
  SleepTimerNotifier.new,
);

sealed class SleepTimerState {
  const SleepTimerState();

  factory SleepTimerState.idle() => const SleepTimerStateIdle();

  factory SleepTimerState.sleeping({required DateTime startTime}) =>
      SleepTimerStateSleeping(startTime: startTime);
}

class SleepTimerStateIdle extends SleepTimerState {
  const SleepTimerStateIdle();
}

class SleepTimerStateSleeping extends SleepTimerState {
  final DateTime startTime;

  const SleepTimerStateSleeping({required this.startTime});
}

