import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../feeding/presentation/timeline/timeline_formatters.dart';
import '../../model/sleep_record.dart';

class SleepTimelineList extends ConsumerWidget {
  final List<SleepRecord> records;
  final bool shrinkWrap;
  final ScrollPhysics? physics;

  const SleepTimelineList({
    super.key,
    required this.records,
    required this.shrinkWrap,
    required this.physics,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (records.isEmpty) {
      return const Padding(
        padding: EdgeInsets.only(top: 8, bottom: 12),
        child: Text(
          '暂无睡眠记录',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    final sorted = [...records]..sort((a, b) => b.startTime.compareTo(a.startTime));

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final grouped = <DateTime, List<SleepRecord>>{};
    for (final record in sorted) {
      final dayKey = DateTime(record.startTime.year, record.startTime.month, record.startTime.day);
      (grouped[dayKey] ??= <SleepRecord>[]).add(record);
    }

    final dayKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    final items = <_SleepListItem>[];
    var runningIndex = 0;
    for (final dayKey in dayKeys) {
      items.add(_SleepListItemHeader(dayKey));
      final dayRecords = grouped[dayKey]!;
      for (final record in dayRecords) {
        runningIndex += 1;
        items.add(_SleepListItemRecord(record: record, displayIndex: runningIndex));
      }
    }

    return ListView.builder(
      shrinkWrap: shrinkWrap,
      physics: physics,
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        if (item is _SleepListItemHeader) {
          return _SleepSectionHeader(today: today, dayKey: item.dayKey);
        }
        final recordItem = item as _SleepListItemRecord;
        return _SleepRecordCard(
          record: recordItem.record,
          displayIndex: recordItem.displayIndex,
          today: today,
        );
      },
    );
  }
}

class _SleepSectionHeader extends StatelessWidget {
  final DateTime today;
  final DateTime dayKey;

  const _SleepSectionHeader({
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

class _SleepRecordCard extends StatelessWidget {
  final SleepRecord record;
  final int displayIndex;
  final DateTime today;

  const _SleepRecordCard({
    required this.record,
    required this.displayIndex,
    required this.today,
  });

  @override
  Widget build(BuildContext context) {
    final dateLine = formatCardDateLine(today: today, time: record.startTime);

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
                    Text(
                      record.formattedDuration,
                      style: TextStyle(
                        color: Colors.indigo[200],
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text(
                  '🌙 睡眠',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  getTimeAgo(record.startTime),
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
        color: Colors.indigo[900],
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
}

sealed class _SleepListItem {
  const _SleepListItem();
}

class _SleepListItemHeader extends _SleepListItem {
  final DateTime dayKey;

  const _SleepListItemHeader(this.dayKey);
}

class _SleepListItemRecord extends _SleepListItem {
  final SleepRecord record;
  final int displayIndex;

  const _SleepListItemRecord({
    required this.record,
    required this.displayIndex,
  });
}

