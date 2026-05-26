import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/feed_record.dart';
import '../provider/feeding_provider.dart';

class TimelineWidget extends ConsumerWidget {
  final List<FeedRecord> records;

  const TimelineWidget({
    super.key,
    required this.records,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (records.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.restaurant,
              color: Colors.grey[700],
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              '暂无喂养记录',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '点击"开始喂奶"记录第一次喂养',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: records.length,
      itemBuilder: (context, index) {
        final record = records[index];
        return _buildTimelineItem(context, ref, record, index);
      },
    );
  }

  Widget _buildTimelineItem(BuildContext context, WidgetRef ref, FeedRecord record, int index) {
    final typeLabel = _formatFeedingTypeLabel(record.feedingType);
    final notesText = record.notes?.trim().isEmpty ?? true ? null : record.notes!.trim();

    return GestureDetector(
      onLongPress: () {
        _showDeleteConfirmationDialog(context, ref, record);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey[800]!,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            _buildIndexIndicator(index),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${record.formattedStartTime} - ${record.formattedEndTime}',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        record.formattedDuration,
                        style: TextStyle(
                          color: Colors.blue[300],
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  if (typeLabel != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      typeLabel,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  _buildDurationBar(record.duration),
                  const SizedBox(height: 4),
                  Text(
                    _getTimeAgo(record.startTime),
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                  if (notesText != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      notesText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndexIndicator(int index) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.blue[900],
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '${index + 1}',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildDurationBar(Duration duration) {
    final totalMinutes = duration.inMinutes;
    final maxMinutes = 60;
    final percentage = totalMinutes / maxMinutes;
    final clampedPercentage = percentage > 1.0 ? 1.0 : percentage;

    return Container(
      height: 6,
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(3),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: clampedPercentage,
        child: Container(
          decoration: BoxDecoration(
            color: _getDurationColor(totalMinutes),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }

  Color _getDurationColor(int minutes) {
    if (minutes < 10) return Colors.red[400]!;
    if (minutes < 20) return Colors.orange[400]!;
    if (minutes < 30) return Colors.yellow[400]!;
    if (minutes < 40) return Colors.green[400]!;
    return Colors.blue[400]!;
  }

  String _getTimeAgo(DateTime time) {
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

  String? _formatFeedingTypeLabel(String? feedingType) {
    final type = feedingType?.trim();
    if (type == null || type.isEmpty) return null;
    if (type == '配方奶') return '🍼 配方奶';
    if (type == '泵出母乳') return '🧴 泵出母乳';
    if (type == '母乳') return '🤱 母乳';
    return type;
  }

  Future<void> _showDeleteConfirmationDialog(BuildContext context, WidgetRef ref, FeedRecord record) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            '删除记录',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            '确定要删除这条喂奶记录吗？\n\n${record.formattedStartTime} - ${record.formattedEndTime}\n${record.formattedDuration}',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                '取消',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _deleteRecord(ref, record);
              },
              style: TextButton.styleFrom(
                backgroundColor: Colors.red[900],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              child: Text(
                '删除',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteRecord(WidgetRef ref, FeedRecord record) async {
    try {
      final repository = ref.read(feedingRepositoryProvider);
      await repository.deleteRecord(record.id);
      // Riverpod会自动刷新UI，因为feedRecordsProvider会监听Repository的变化
    } catch (error) {
      // 在实际应用中，这里应该显示错误提示
      print('删除记录失败: $error');
    }
  }
}
