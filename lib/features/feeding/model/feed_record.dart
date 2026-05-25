import 'package:hive/hive.dart';

part 'feed_record.g.dart';

@HiveType(typeId: 0)
class FeedRecord {
  @HiveField(0)
  final String id;
  
  @HiveField(1)
  final DateTime startTime;
  
  @HiveField(2)
  final DateTime endTime;
  
  @HiveField(3)
  final Duration duration;

  FeedRecord({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.duration,
  });

  factory FeedRecord.create({
    required DateTime startTime,
    required DateTime endTime,
  }) {
    final duration = endTime.difference(startTime);
    return FeedRecord(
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
    final minutes = duration.inMinutes;
    final seconds = duration.inSeconds % 60;
    if (minutes > 0) {
      return '$minutes min ${seconds > 0 ? '$seconds sec' : ''}'.trim();
    }
    return '$seconds sec';
  }

  String _formatTime(DateTime time) {
    final hour = time.hour;
    final minute = time.minute;
    final period = hour >= 12 ? 'PM' : 'AM';
    final hour12 = hour % 12 == 0 ? 12 : hour % 12;
    return '${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'startTime': startTime.toIso8601String(),
      'endTime': endTime.toIso8601String(),
      'duration': duration.inSeconds,
    };
  }

  factory FeedRecord.fromMap(Map<String, dynamic> map) {
    return FeedRecord(
      id: map['id'],
      startTime: DateTime.parse(map['startTime']),
      endTime: DateTime.parse(map['endTime']),
      duration: Duration(seconds: map['duration']),
    );
  }
}