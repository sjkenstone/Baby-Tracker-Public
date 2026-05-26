import 'package:hive/hive.dart';

part 'feed_record.g.dart';

@HiveType(typeId: 1)
enum FeedSide {
  @HiveField(0) left,
  @HiveField(1) right,
  @HiveField(2) both,
}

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
  
  @HiveField(4)
  final FeedSide feedSide;

  @HiveField(5)
  final String? feedingType;

  @HiveField(6)
  final String? notes;

  FeedRecord({
    required this.id,
    required this.startTime,
    required this.endTime,
    required this.duration,
    required this.feedSide,
    required this.feedingType,
    required this.notes,
  });

  factory FeedRecord.create({
    required DateTime startTime,
    required DateTime endTime,
    required FeedSide feedSide,
    String? feedingType,
    String? notes,
  }) {
    final duration = endTime.difference(startTime);
    return FeedRecord(
      id: '${startTime.millisecondsSinceEpoch}_${endTime.millisecondsSinceEpoch}',
      startTime: startTime,
      endTime: endTime,
      duration: duration,
      feedSide: feedSide,
      feedingType: feedingType,
      notes: notes,
    );
  }

  factory FeedRecord.createManual({
    required DateTime startTime,
    required DateTime endTime,
    String? feedingType,
    String? notes,
  }) {
    final duration = endTime.difference(startTime);
    return FeedRecord(
      id: 'manual_${startTime.millisecondsSinceEpoch}_${endTime.millisecondsSinceEpoch}',
      startTime: startTime,
      endTime: endTime,
      duration: duration,
      feedSide: FeedSide.left, // 手动补录使用默认值
      feedingType: feedingType,
      notes: notes,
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
      'feedSide': feedSide.name,
      'feedingType': feedingType,
      'notes': notes,
    };
  }

  factory FeedRecord.fromMap(Map<String, dynamic> map) {
    FeedSide feedSide;
    try {
      feedSide = FeedSide.values.firstWhere(
        (side) => side.name == map['feedSide'],
        orElse: () => FeedSide.left,
      );
    } catch (e) {
      feedSide = FeedSide.left;
    }
    
    return FeedRecord(
      id: map['id'],
      startTime: DateTime.parse(map['startTime']),
      endTime: DateTime.parse(map['endTime']),
      duration: Duration(seconds: map['duration']),
      feedSide: feedSide,
      feedingType: map['feedingType'] as String?,
      notes: map['notes'] as String?,
    );
  }
}
