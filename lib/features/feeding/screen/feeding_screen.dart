import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../provider/feeding_provider.dart';
import '../widget/timeline_widget.dart';

class FeedingScreen extends ConsumerWidget {
  const FeedingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerState = ref.watch(feedingTimerProvider);
    final todayStats = ref.watch(todayStatsProvider);
    final feedRecords = ref.watch(feedRecordsProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildHeader(context),
              const SizedBox(height: 24),
              _buildStats(todayStats),
              const SizedBox(height: 32),
              _buildMainButton(context, timerState, ref),
              const SizedBox(height: 32),
              _buildTimelineHeader(),
              const SizedBox(height: 12),
              Expanded(
                child: feedRecords.when(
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
                ),
              ),
            ],
          ),
        ),
      ),
    );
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
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatItem(
            '今日次数',
            '${stats['count']}',
            Icons.restaurant,
          ),
          _buildStatItem(
            '总时长',
            '${stats['totalDuration'].inMinutes} min',
            Icons.timer,
          ),
          _buildStatItem(
            '平均时长',
            stats['count'] > 0
                ? '${stats['averageDuration'].inMinutes} min'
                : '-',
            Icons.timeline,
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(
          icon,
          color: Colors.white70,
          size: 20,
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            color: Colors.white54,
            fontSize: 11,
          ),
        ),
      ],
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
                ref.read(feedingTimerProvider.notifier).stopFeeding();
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

  Widget _buildTimelineHeader() {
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
        Text(
          '时间线',
          style: TextStyle(
            color: Colors.white54,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}