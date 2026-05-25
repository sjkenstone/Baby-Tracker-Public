import 'package:flutter/material.dart';

import '../model/feed_record.dart';

class TimelineWidget extends StatelessWidget {
  final List<FeedRecord> records;

  const TimelineWidget({
    super.key,
    required this.records,
  });

  @override
  Widget build(BuildContext context) {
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
        return _buildTimelineItem(record, index);
      },
    );
  }

  Widget _buildTimelineItem(FeedRecord record, int index) {
    return Container(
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
              ],
            ),
          ),
        ],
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
}