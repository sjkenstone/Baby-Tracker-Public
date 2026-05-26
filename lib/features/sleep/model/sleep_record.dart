import 'package:hive/hive.dart';

part 'sleep_record.g.dart';

@HiveType(typeId: 2)
class SleepRecord {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime startTime;

  @HiveField(2)
  final DateTime endTime;

  @HiveField(3)
  final Duration duration;

  SleepRecord({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.duration,
  });

  factory SleepRecord.create({
    required DateTime startTime,
    required DateTime endTime,
  }) {
    final duration = endTime.difference(startTime);
    return SleepRecord(
      id: '${startTime.millisecondsSinceEpoch}_${endTime.millisecondsSinceEpoch}',
      startTime: startTime,
      endTime: endTime,
      duration: duration,
    );
  }

  String get formattedStartTime {
    return _formatTime(startTime);
  }

  String get formattedEndTime {
    return _formatTime(endTime);
  }

  String get formattedDuration {
    final totalSeconds = duration.inSeconds;
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    if (hours > 0) return '${hours}h ${minutes}m';
    if (minutes > 0) return '${minutes}m ${seconds}s';
    return '${seconds}s';
  }

  String _formatTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    return '${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
  }
}

