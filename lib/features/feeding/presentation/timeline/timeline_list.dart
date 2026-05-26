import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../model/feed_record.dart';
import 'timeline_formatters.dart';
import 'timeline_record_card.dart';

class TimelineList extends ConsumerWidget {
  final List<FeedRecord> records;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  const TimelineList({
    super.key,
    required this.records,
    this.shrinkWrap = false,
    this.physics,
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

    final sortedRecords = [...records]..sort((a, b) => b.startTime.compareTo(a.startTime));

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final grouped = <DateTime, List<FeedRecord>>{};
    for (final record in sortedRecords) {
      final dayKey = DateTime(
        record.startTime.year,
        record.startTime.month,
        record.startTime.day,
      );
      (grouped[dayKey] ??= <FeedRecord>[]).add(record);
    }

    final dayKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    final items = <_TimelineListItem>[];
    var runningIndex = 0;
    for (final dayKey in dayKeys) {
      items.add(_TimelineListItemHeader(dayKey));
      final dayRecords = grouped[dayKey]!;
      for (final record in dayRecords) {
        runningIndex += 1;
        items.add(_TimelineListItemRecord(record: record, displayIndex: runningIndex));
      }
    }

    return ListView.builder(
      shrinkWrap: shrinkWrap,
      physics: physics,
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        if (item is _TimelineListItemHeader) {
          return _TimelineSectionHeader(today: today, dayKey: item.dayKey);
        }
        final recordItem = item as _TimelineListItemRecord;
        return TimelineRecordCard(
          record: recordItem.record,
          displayIndex: recordItem.displayIndex,
          today: today,
        );
      },
    );
  }
}

class _TimelineSectionHeader extends StatelessWidget {
  final DateTime today;
  final DateTime dayKey;

  const _TimelineSectionHeader({
    required this.today,
    required this.dayKey,
  });

  @override
  Widget build(BuildContext context) {
    final title = formatSectionTitle(today: today, dayKey: dayKey);
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 1,
              color: Colors.grey[850],
            ),
          ),
        ],
      ),
    );
  }
}

sealed class _TimelineListItem {
  const _TimelineListItem();
}

class _TimelineListItemHeader extends _TimelineListItem {
  final DateTime dayKey;

  const _TimelineListItemHeader(this.dayKey);
}

class _TimelineListItemRecord extends _TimelineListItem {
  final FeedRecord record;
  final int displayIndex;

  const _TimelineListItemRecord({
    required this.record,
    required this.displayIndex,
  });
}
