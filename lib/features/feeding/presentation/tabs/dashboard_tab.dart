import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../model/feed_record.dart';
import '../../provider/feeding_provider.dart';

class DashboardTab extends ConsumerWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context),
          _buildReminderBanner(),
          Consumer(
            builder: (context, ref, child) {
              final todayStats = ref.watch(todayStatsProvider);
              return _buildStats(todayStats);
            },
          ),
          const SizedBox(height: 16),
          Consumer(
            builder: (context, ref, child) {
              final insight = ref.watch(feedingIntervalInsightProvider);
              return _buildIntervalInsightCard(insight);
            },
          ),
          const SizedBox(height: 16),
          Consumer(
            builder: (context, ref, child) {
              final stats = ref.watch(sevenDayStatsProvider);
              return _buildSevenDayTrendCard(stats);
            },
          ),
          const SizedBox(height: 16),
          Consumer(
            builder: (context, ref, child) {
              final lastRecord = ref.watch(lastFeedRecordProvider);
              return _buildLastFeedingCard(lastRecord);
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildReminderBanner() {
    return Consumer(
      builder: (context, ref, child) {
        final reminderState = ref.watch(feedingReminderProvider);

        if (reminderState is FeedingReminderStateWarning) {
          return Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 16),
            child: _buildReminderCard(
              message: '距离上次喂奶已超过 3 小时',
              icon: Icons.access_time,
              accentColor: Colors.amber[300]!,
            ),
          );
        }

        if (reminderState is FeedingReminderStateAlert) {
          return Padding(
            padding: const EdgeInsets.only(top: 16, bottom: 16),
            child: _buildReminderCard(
              message: '建议喂奶',
              icon: Icons.notifications_active_outlined,
              accentColor: Colors.red[300]!,
            ),
          );
        }

        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildReminderCard({
    required String message,
    required IconData icon,
    required Color accentColor,
  }) {
    final background = Colors.grey[900]!;
    final borderColor = accentColor.withOpacity(0.28);
    final iconColor = accentColor.withOpacity(0.9);

    return Card(
      color: background,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: borderColor, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Icon(icon, color: iconColor, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  height: 1.2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntervalInsightCard(FeedingIntervalInsight insight) {
    return Card(
      color: Colors.grey[900],
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey[850]!, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '喂奶间隔',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            _buildIntervalRow(
              title: '最近间隔',
              value: _formatInterval(insight.latestInterval),
            ),
            const SizedBox(height: 8),
            _buildIntervalRow(
              title: '今日平均间隔',
              value: _formatInterval(insight.todayAverageInterval),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIntervalRow({required String title, required String value}) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  String _formatInterval(Duration? duration) {
    if (duration == null) return '—';
    if (duration.isNegative) return '—';
    if (duration.inMinutes < 1) return '<1m';
    final hours = duration.inHours;
    final minutes = duration.inMinutes % 60;
    if (hours <= 0) return '${duration.inMinutes}m';
    if (minutes == 0) return '${hours}h';
    return '${hours}h ${minutes}m';
  }

  Widget _buildLastFeedingCard(AsyncValue<FeedRecord?> lastRecord) {
    return lastRecord.when(
      data: (record) {
        if (record == null) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.history,
                  color: Colors.white70,
                  size: 22,
                ),
                SizedBox(width: 10),
                Text(
                  '暂无喂奶记录',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          );
        }

        final timeText = DateFormat('h:mm a').format(record.startTime);
        final minutes = record.duration.inMinutes;
        final durationText = minutes > 0 ? '$minutes 分钟' : '<1 分钟';
        final diff = DateTime.now().difference(record.endTime);
        final timeAgoText = _formatTimeAgo(diff);

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.grey[900],
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.history,
                    color: Colors.white70,
                    size: 22,
                  ),
                  SizedBox(width: 10),
                  Text(
                    '上次喂奶',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(
                timeText,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text(
                    '持续 $durationText',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '· 距离现在 $timeAgoText',
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
      loading: () => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white70,
              ),
            ),
            SizedBox(width: 10),
            Text(
              '上次喂奶加载中…',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
      error: (error, stack) => Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Icon(
              Icons.error_outline,
              color: Colors.red[300],
              size: 22,
            ),
            const SizedBox(width: 10),
            const Text(
              '上次喂奶加载失败',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTimeAgo(Duration diff) {
    if (diff.isNegative) return '刚刚';

    final totalMinutes = diff.inMinutes;
    if (totalMinutes < 1) return '刚刚';
    if (totalMinutes < 60) return '${totalMinutes}分钟前';

    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours < 24) {
      return minutes == 0 ? '${hours}小时前' : '${hours}小时${minutes}分钟前';
    }

    final days = hours ~/ 24;
    final remHours = hours % 24;
    if (remHours == 0 && minutes == 0) return '${days}天前';
    if (minutes == 0) return '${days}天${remHours}小时前';
    return '${days}天${remHours}小时${minutes}分钟前';
  }

  Widget _buildHeader(BuildContext context) {
    final now = DateTime.now();
    final formattedTime = DateFormat('HH:mm').format(now);
    final formattedDate = DateFormat('EEEE, MMMM d').format(now);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '宝宝喂养记录',
          style: TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          formattedTime,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 18,
          ),
        ),
        Text(
          formattedDate,
          style: const TextStyle(
            color: Colors.white54,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildStats(Map<String, dynamic> stats) {
    final count = stats['count'] as int? ?? 0;
    final totalDuration = stats['totalDuration'] as Duration? ?? Duration.zero;
    final averageDuration = stats['averageDuration'] as Duration? ?? Duration.zero;

    return Row(
      children: [
        Expanded(
          child: _buildSummaryCard(
            label: '今日次数',
            value: '$count 次',
            icon: Icons.restaurant,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildSummaryCard(
            label: '总时长',
            value: _formatDurationShort(totalDuration),
            icon: Icons.timer,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _buildSummaryCard(
            label: '平均时长',
            value: count > 0 ? _formatAverageMinutes(averageDuration) : '-',
            icon: Icons.timeline,
          ),
        ),
      ],
    );
  }

  Widget _buildSummaryCard({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Card(
      color: Colors.grey[900],
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey[850]!, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white70, size: 20),
            const SizedBox(height: 10),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                height: 1.0,
                letterSpacing: 0.2,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white54,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDurationShort(Duration duration) {
    if (duration.isNegative) return '0m';
    final totalMinutes = duration.inMinutes;
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;

    if (hours <= 0) {
      return '${minutes}m';
    }
    if (minutes == 0) {
      return '${hours}h';
    }
    return '${hours}h ${minutes}m';
  }

  String _formatAverageMinutes(Duration duration) {
    if (duration.isNegative) return '0 min';
    final minutes = duration.inMinutes;
    if (minutes <= 0) return '<1 min';
    return '$minutes min';
  }

  Widget _buildSevenDayTrendCard(List<DailyFeedingStat> stats) {
    final maxCount = stats.fold<int>(0, (maxValue, item) {
      return item.count > maxValue ? item.count : maxValue;
    });
    final maxY = (maxCount <= 0 ? 3 : (maxCount + 1)).toDouble();
    final interval = maxY <= 6 ? 1.0 : 2.0;

    final groups = List<BarChartGroupData>.generate(stats.length, (index) {
      final item = stats[index];
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: item.count.toDouble(),
            width: 14,
            borderRadius: BorderRadius.circular(6),
            color: Colors.blue[300],
          ),
        ],
      );
    });

    return Card(
      color: Colors.grey[900],
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey[850]!, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '近 7 天趋势',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              '每日喂奶次数',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 180,
              child: BarChart(
                BarChartData(
                  maxY: maxY,
                  barGroups: groups,
                  alignment: BarChartAlignment.spaceAround,
                  barTouchData: BarTouchData(enabled: false),
                  gridData: FlGridData(show: false),
                  borderData: FlBorderData(show: false),
                  titlesData: FlTitlesData(
                    topTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    rightTitles: const AxisTitles(
                      sideTitles: SideTitles(showTitles: false),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 26,
                        interval: interval,
                        getTitlesWidget: (value, meta) {
                          if (value % interval != 0) return const SizedBox.shrink();
                          return Text(
                            value.toInt().toString(),
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          );
                        },
                      ),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 28,
                        getTitlesWidget: (value, meta) {
                          final index = value.toInt();
                          if (index < 0 || index >= stats.length) {
                            return const SizedBox.shrink();
                          }
                          return Padding(
                            padding: const EdgeInsets.only(top: 8),
                            child: Text(
                              DateFormat('E').format(stats[index].day),
                              style: const TextStyle(
                                color: Colors.white54,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                swapAnimationDuration: Duration.zero,
              ),
            ),
            if (maxCount <= 0) ...[
              const SizedBox(height: 10),
              const Text(
                '近 7 天暂无喂奶记录',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
