import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../model/feed_record.dart';
import '../../provider/feeding_provider.dart';
import 'timeline_formatters.dart';
import 'timeline_more_menu_sheet.dart';

class TimelineRecordCard extends ConsumerWidget {
  final FeedRecord record;
  final int displayIndex;
  final DateTime today;

  const TimelineRecordCard({
    super.key,
    required this.record,
    required this.displayIndex,
    required this.today,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final typeLabel = formatFeedingTypeLabel(record.feedingType);
    final notesText = record.notes?.trim().isEmpty ?? true ? null : record.notes!.trim();
    final dateLine = formatCardDateLine(today: today, time: record.startTime);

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
            _buildIndexIndicator(displayIndex),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateLine,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${record.formattedStartTime} - ${record.formattedEndTime}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 84),
                            child: Text(
                              formatDurationCompact(record.duration),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              softWrap: false,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: Colors.blue[300],
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            onPressed: () {
                              showTimelineMoreMenu(
                                context: context,
                                ref: ref,
                                record: record,
                                onDelete: () => _showDeleteConfirmationDialog(context, ref, record),
                              );
                            },
                            icon: const Icon(
                              Icons.more_vert,
                              color: Colors.white70,
                              size: 20,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 40,
                              minHeight: 40,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (typeLabel != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      typeLabel,
                      style: const TextStyle(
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
                    getTimeAgo(record.startTime),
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
          '$index',
          style: const TextStyle(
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

  Future<void> _showDeleteConfirmationDialog(
    BuildContext context,
    WidgetRef ref,
    FeedRecord record,
  ) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            '删除记录',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            '确定要删除这条喂奶记录吗？\n\n${record.formattedStartTime} - ${record.formattedEndTime}\n${record.formattedDuration}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text(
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
                await _deleteRecordWithUndo(context, ref, record);
              },
              style: TextButton.styleFrom(
                backgroundColor: Colors.red[900],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              child: const Text(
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

  Future<void> _deleteRecordWithUndo(
    BuildContext context,
    WidgetRef ref,
    FeedRecord record,
  ) async {
    try {
      final repository = ref.read(feedingRepositoryProvider);
      await repository.deleteRecord(record.id);
      ScaffoldMessenger.of(context).hideCurrentSnackBar();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('已删除记录'),
          backgroundColor: Colors.grey[850],
          behavior: SnackBarBehavior.floating,
          action: SnackBarAction(
            label: '撤销',
            textColor: Colors.blue[300],
            onPressed: () async {
              await repository.addRecord(record);
            },
          ),
        ),
      );
    } catch (error) {
      print('删除记录失败: $error');
    }
  }
}
