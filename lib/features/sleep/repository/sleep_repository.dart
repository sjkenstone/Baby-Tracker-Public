import 'dart:async';

import 'package:hive/hive.dart';

import '../../../core/hive_init.dart';
import '../model/sleep_record.dart';

class SleepRepository {
  late Box<SleepRecord> _box;
  final StreamController<List<SleepRecord>> _streamController =
      StreamController<List<SleepRecord>>.broadcast();
  bool _isInitialized = false;
  final Completer<void> _initializationCompleter = Completer<void>();

  Future<void> init() async {
    if (_isInitialized) return;

    try {
      _box = await Hive.openBox<SleepRecord>(HiveInit.sleepRecordsBox);
      _isInitialized = true;
      _initializationCompleter.complete();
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

  Future<void> addRecord(SleepRecord record) async {
    await _ensureInitialized();
    await _box.put(record.id, record);
    _notifyListeners();
  }

  Stream<List<SleepRecord>> watchAllRecords() async* {
    try {
      await _ensureInitialized();
    } catch (_) {
      yield [];
      return;
    }

    yield _sorted(_box.values.toList());
    yield* _streamController.stream;
  }

  List<SleepRecord> _sorted(List<SleepRecord> list) {
    list.sort((a, b) => b.startTime.compareTo(a.startTime));
    return list;
  }

  void _notifyListeners() {
    try {
      _streamController.add(_sorted(_box.values.toList()));
    } catch (_) {
      _streamController.add([]);
    }
  }

  void dispose() {
    _streamController.close();
  }
}

