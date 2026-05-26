import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../model/feed_record.dart';
import '../provider/feeding_provider.dart';
import '../widget/timeline_widget.dart';

class FeedingScreen extends ConsumerStatefulWidget {
  const FeedingScreen({super.key});

  @override
  ConsumerState<FeedingScreen> createState() => _FeedingScreenState();
}

class _FeedingScreenState extends ConsumerState<FeedingScreen> {
  int _currentIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: _currentIndex,
          children: [
            _buildDashboardTab(),
            _buildFeedTab(isActive: _currentIndex == 1),
            _buildHistoryTab(),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showQuickActions(context);
        },
        backgroundColor: Colors.blue[800],
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: NavigationBar(
        backgroundColor: Colors.black,
        indicatorColor: Colors.grey[850],
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: '概览',
          ),
          NavigationDestination(
            icon: Icon(Icons.timer_outlined),
            selectedIcon: Icon(Icons.timer),
            label: '喂奶',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: '历史',
          ),
        ],
      ),
    );
  }

  void _showQuickActions(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[700],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 6),
              ListTile(
                leading: const Icon(Icons.timer_outlined, color: Colors.white),
                title: const Text(
                  '开始喂奶',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  setState(() {
                    _currentIndex = 1;
                  });
                },
              ),
              ListTile(
                leading: const Icon(Icons.add, color: Colors.white),
                title: const Text(
                  '补录记录',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                onTap: () {
                  Navigator.of(context).pop();
                  _showManualAddBottomSheet(this.context, ref);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildDashboardTab() {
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

  Widget _buildFeedTab({required bool isActive}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTabHeader(
            title: '喂奶',
            trailing: GestureDetector(
              onTap: () {
                _showManualAddBottomSheet(context, ref);
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue[800],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.add,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      '补录',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
          if (isActive)
            Consumer(
              builder: (context, ref, child) {
                final timerState = ref.watch(feedingTimerProvider);
                return _buildMainButton(context, timerState, ref);
              },
            ),
          const Spacer(),
        ],
      ),
    );
  }

  Widget _buildHistoryTab() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTabHeader(title: '历史'),
          const SizedBox(height: 12),
          Expanded(
            child: Consumer(
              builder: (context, ref, child) {
                final feedRecords = ref.watch(feedRecordsProvider);
                return feedRecords.when(
                  data: (records) => TimelineWidget(records: records),
                  loading: () => const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                  error: (error, stack) => Center(
                    child: Text(
                      '加载失败',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTabHeader({required String title, Widget? trailing}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.w800,
          ),
        ),
        if (trailing != null) trailing,
      ],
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
              context: context,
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
              context: context,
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
    required BuildContext context,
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
            child: Row(
              children: [
                Icon(
                  Icons.history,
                  color: Colors.white70,
                  size: 22,
                ),
                const SizedBox(width: 10),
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
              Row(
                children: [
                  Icon(
                    Icons.history,
                    color: Colors.white70,
                    size: 22,
                  ),
                  const SizedBox(width: 10),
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
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    '· 距离现在 $timeAgoText',
                    style: TextStyle(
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
        child: Row(
          children: [
            SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white70,
              ),
            ),
            const SizedBox(width: 10),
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
            Text(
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
        Text(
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
          style: TextStyle(
            color: Colors.white70,
            fontSize: 18,
          ),
        ),
        Text(
          formattedDate,
          style: TextStyle(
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
    final averageDuration =
        stats['averageDuration'] as Duration? ?? Duration.zero;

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

  Widget _buildMainButton(
    BuildContext context,
    FeedingTimerState timerState,
    WidgetRef ref,
  ) {
    return Column(
      children: [
        // 计时器显示区域（仅在喂奶进行中时显示）
        if (timerState is FeedingTimerStateFeeding) ...[
          Consumer(
            builder: (context, ref, child) {
              final formattedTime = ref.watch(feedingTimerProvider.notifier).formattedElapsedTime;
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                child: Text(
                  formattedTime,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 48,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.5,
                  ),
                ),
              );
            },
          ),
        ],
        // 主按钮
        Center(
          child: GestureDetector(
            onTap: () {
              if (timerState is FeedingTimerStateIdle) {
                ref.read(feedingTimerProvider.notifier).startFeeding();
              } else if (timerState is FeedingTimerStateFeeding) {
                _showStopFeedingBottomSheet(context, ref);
              }
            },
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              height: 140,
              decoration: BoxDecoration(
                color: timerState is FeedingTimerStateFeeding
                    ? Colors.red[900]
                    : Colors.blue[900],
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: (timerState is FeedingTimerStateFeeding
                            ? Colors.red
                            : Colors.blue)
                        .withOpacity(0.3),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      timerState is FeedingTimerStateFeeding
                          ? Icons.stop_circle
                          : Icons.play_circle_fill,
                      color: Colors.white,
                      size: 36,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      timerState is FeedingTimerStateFeeding
                          ? '结束喂奶'
                          : '开始喂奶',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (timerState is FeedingTimerStateFeeding) ...[
                      const SizedBox(height: 4),
                      Consumer(
                        builder: (context, ref, child) {
                          final elapsed = ref.watch(feedingTimerProvider.notifier).elapsedTime;
                          final minutes = elapsed.inMinutes;
                          final seconds = elapsed.inSeconds % 60;
                          return Text(
                            '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimelineHeader(BuildContext context, WidgetRef ref) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          '今日记录',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Row(
          children: [
            Text(
              '时间线',
              style: TextStyle(
                color: Colors.white54,
                fontSize: 14,
              ),
            ),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () {
                _showManualAddBottomSheet(context, ref);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue[800],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.add,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '补录',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  void _showManualAddBottomSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      isScrollControlled: true,
      builder: (context) {
        return _ManualAddBottomSheet(ref: ref);
      },
    );
  }

  void _showStopFeedingBottomSheet(BuildContext context, WidgetRef ref) {
    final timerNotifier = ref.read(feedingTimerProvider.notifier);
    timerNotifier.prepareStop();

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      isScrollControlled: true,
      builder: (context) {
        return _StopFeedingBottomSheet(ref: ref);
      },
    ).whenComplete(() {
      timerNotifier.resumeAfterStopCanceled();
    });
  }
}

class _ManualAddBottomSheet extends ConsumerStatefulWidget {
  final WidgetRef ref;

  const _ManualAddBottomSheet({required this.ref});

  @override
  ConsumerState<_ManualAddBottomSheet> createState() => _ManualAddBottomSheetState();
}

class _ManualAddBottomSheetState extends ConsumerState<_ManualAddBottomSheet> {
  DateTime _selectedTime = DateTime.now();
  int _selectedDuration = 10; // 默认10分钟
  bool _isSaving = false;
  final List<int> _durationOptions = [5, 10, 15, 20, 30];
  String _selectedFeedingType = '母乳';
  final TextEditingController _notesController = TextEditingController();
  final List<String> _quickNotes = const ['吐奶', '边吃边睡', '吃得少'];

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  DateTime get _computedEndTime {
    return _selectedTime.add(Duration(minutes: _selectedDuration));
  }

  Future<void> _selectTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedTime),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.blue,
              onPrimary: Colors.white,
              surface: Colors.grey,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedTime = DateTime(
          _selectedTime.year,
          _selectedTime.month,
          _selectedTime.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  Future<void> _selectEndTime() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_computedEndTime),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.blue,
              onPrimary: Colors.white,
              surface: Colors.grey,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null) return;

    var endTime = DateTime(
      _selectedTime.year,
      _selectedTime.month,
      _selectedTime.day,
      picked.hour,
      picked.minute,
    );

    if (endTime.isBefore(_selectedTime)) {
      endTime = endTime.add(const Duration(days: 1));
    }

    final minutes = endTime.difference(_selectedTime).inMinutes;
    if (minutes <= 0) {
      _showError('结束时间必须晚于开始时间');
      return;
    }

    setState(() {
      _selectedDuration = minutes;
    });
  }

  Future<void> _saveRecord() async {
    // 防抖：如果正在保存，直接返回
    if (_isSaving) return;
    
    // 立即设置保存状态，防止重复点击
    setState(() {
      _isSaving = true;
    });

    try {
      // 验证时间不能是未来时间
      final now = DateTime.now();
      if (_selectedTime.isAfter(now)) {
        _showError('开始时间不能是未来时间');
        return;
      }

      // 计算结束时间
      final endTime = _selectedTime.add(Duration(minutes: _selectedDuration));
      
      // 验证结束时间不能超过当前时间（对于补录记录）
      if (endTime.isAfter(now)) {
        _showError('喂奶结束时间不能超过当前时间');
        return;
      }

      // 创建记录对象（手动补录使用默认侧别）
      final record = FeedRecord.createManual(
        startTime: _selectedTime,
        endTime: endTime,
        feedingType: _selectedFeedingType,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      );

      // 保存到数据库
      final repository = widget.ref.read(feedingRepositoryProvider);
      await repository.addRecord(record);

      // 保存成功后关闭Bottom Sheet
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      _showError('保存失败: $error');
    } finally {
      // 无论成功还是失败，都重置保存状态
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red[900],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[700],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            '手动补录喂奶记录',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          // 开始时间选择
          GestureDetector(
            onTap: _selectTime,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '开始时间',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('HH:mm').format(_selectedTime),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.access_time,
                    color: Colors.blue[300],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // 结束时间选择
          GestureDetector(
            onTap: _selectEndTime,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '结束时间',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('HH:mm').format(_computedEndTime),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.access_time,
                    color: Colors.blue[300],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // 持续时长选择
          Text(
            '持续时长',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _durationOptions.map((duration) {
              final isSelected = _selectedDuration == duration;
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedDuration = duration;
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.blue[800] : Colors.grey[800],
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$duration 分钟',
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.white70,
                      fontSize: 14,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
          Text(
            '类型',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildTypeChip('母乳'),
              _buildTypeChip('配方奶'),
              _buildTypeChip('泵出母乳'),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            maxLines: 1,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: '添加备注...',
              hintStyle: TextStyle(
                color: Colors.white54,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              filled: true,
              fillColor: Colors.grey[800],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _quickNotes.map((tag) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _notesController.text = tag;
                    _notesController.selection = TextSelection.fromPosition(
                      TextPosition(offset: _notesController.text.length),
                    );
                  });
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey[850],
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.grey[800]!, width: 1),
                  ),
                  child: Text(
                    tag,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 32),
          // 按钮区域
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Colors.grey[800],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    '取消',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextButton(
                  onPressed: _isSaving ? null : _saveRecord,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Colors.blue[800],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          '保存',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTypeChip(String label) {
    final isSelected = _selectedFeedingType == label;
    return FilterChip(
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _selectedFeedingType = label;
        });
      },
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.white70,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      backgroundColor: Colors.grey[850],
      selectedColor: Colors.blue[800],
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: isSelected ? Colors.blue[300]! : Colors.grey[800]!,
        width: 1,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    );
  }
}

class _StopFeedingBottomSheet extends ConsumerStatefulWidget {
  final WidgetRef ref;

  const _StopFeedingBottomSheet({required this.ref});

  @override
  ConsumerState<_StopFeedingBottomSheet> createState() =>
      _StopFeedingBottomSheetState();
}

class _StopFeedingBottomSheetState extends ConsumerState<_StopFeedingBottomSheet> {
  bool _isSaving = false;
  String _selectedFeedingType = '母乳';
  final TextEditingController _notesController = TextEditingController();
  final List<String> _quickNotes = const ['吐奶', '边吃边睡', '吃得少'];

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() {
      _isSaving = true;
    });

    try {
      await widget.ref.read(feedingTimerProvider.notifier).stopFeedingWithMeta(
            feedingType: _selectedFeedingType,
            notes: _notesController.text,
          );
      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('保存失败: $error'),
          backgroundColor: Colors.red[900],
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[700],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            '完成本次喂奶',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            '类型',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildTypeChip('母乳'),
              _buildTypeChip('配方奶'),
              _buildTypeChip('泵出母乳'),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            maxLines: 1,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: '添加备注...',
              hintStyle: TextStyle(
                color: Colors.white54,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              filled: true,
              fillColor: Colors.grey[800],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _quickNotes.map((tag) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _notesController.text = tag;
                    _notesController.selection = TextSelection.fromPosition(
                      TextPosition(offset: _notesController.text.length),
                    );
                  });
                },
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey[850],
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.grey[800]!, width: 1),
                  ),
                  child: Text(
                    tag,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: _isSaving
                      ? null
                      : () {
                          Navigator.of(context).pop();
                        },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Colors.grey[800],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    '取消',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextButton(
                  onPressed: _isSaving ? null : _save,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Colors.blue[800],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          '保存',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTypeChip(String label) {
    final isSelected = _selectedFeedingType == label;
    return FilterChip(
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _selectedFeedingType = label;
        });
      },
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.white70,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      backgroundColor: Colors.grey[850],
      selectedColor: Colors.blue[800],
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: isSelected ? Colors.blue[300]! : Colors.grey[800]!,
        width: 1,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    );
  }
}
