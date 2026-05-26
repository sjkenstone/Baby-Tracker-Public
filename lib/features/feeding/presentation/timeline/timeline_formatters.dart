import 'package:intl/intl.dart';

String formatSectionTitle({required DateTime today, required DateTime dayKey}) {
  final yesterday = today.subtract(const Duration(days: 1));
  if (isSameDay(dayKey, today)) return 'Today';
  if (isSameDay(dayKey, yesterday)) return 'Yesterday';
  return DateFormat('MMM d').format(dayKey);
}

String formatCardDateLine({required DateTime today, required DateTime time}) {
  final dayKey = DateTime(time.year, time.month, time.day);
  final yesterday = today.subtract(const Duration(days: 1));
  final timeText = DateFormat('h:mm a').format(time);
  if (isSameDay(dayKey, today)) return 'Today · $timeText';
  if (isSameDay(dayKey, yesterday)) return 'Yesterday · $timeText';
  return '${DateFormat('MMM d, yyyy').format(time)} · $timeText';
}

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

String formatDurationCompact(Duration duration) {
  final totalSeconds = duration.inSeconds.abs();
  final hours = totalSeconds ~/ 3600;
  final minutes = (totalSeconds % 3600) ~/ 60;
  final seconds = totalSeconds % 60;

  if (hours > 0) {
    if (minutes > 0) return '${hours}h ${minutes}m';
    return '${hours}h';
  }
  if (minutes > 0) {
    if (seconds > 0) return '${minutes}m ${seconds}s';
    return '${minutes}m';
  }
  return '${seconds}s';
}

String? formatFeedingTypeLabel(String? feedingType) {
  final type = feedingType?.trim();
  if (type == null || type.isEmpty) return null;
  if (type == '配方奶') return '🍼 配方奶';
  if (type == '泵出母乳') return '🧴 泵出母乳';
  if (type == '母乳') return '🤱 母乳';
  return type;
}

String getTimeAgo(DateTime time) {
  final now = DateTime.now();
  final difference = now.difference(time);

  if (difference.inMinutes < 1) {
    return '刚刚';
  } else if (difference.inMinutes < 60) {
    return '${difference.inMinutes}分钟前';
  } else if (difference.inHours < 24) {
    return '${difference.inHours}小时前';
  } else if (difference.inDays < 7) {
    return '${difference.inDays}天前';
  } else {
    return '${difference.inDays ~/ 7}周前';
  }
}

