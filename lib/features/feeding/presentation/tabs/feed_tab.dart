import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/services.dart';

import '../../provider/feeding_provider.dart';
import '../../../sleep/provider/sleep_provider.dart';
import '../widgets/tab_header.dart';

class FeedTab extends ConsumerWidget {
  final bool isActive;
  final VoidCallback onManualAdd;
  final VoidCallback onStopFeeding;

  const FeedTab({
    super.key,
    required this.isActive,
    required this.onManualAdd,
    required this.onStopFeeding,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TabHeader(
            title: '喂奶',
            trailing: GestureDetector(
              onTap: onManualAdd,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.blue[800],
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.add,
                      color: Colors.white,
                      size: 16,
                    ),
                    SizedBox(width: 4),
                    Text(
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
          if (isActive) ...[
            const _QuickStatusStrip(),
            const SizedBox(height: 14),
            Consumer(
              builder: (context, ref, child) {
                final timerState = ref.watch(feedingTimerProvider);
                return _MainButton(timerState: timerState, onStopFeeding: onStopFeeding);
              },
            ),
          ],
          const Spacer(),
        ],
      ),
    );
  }
}

class _QuickStatusStrip extends ConsumerWidget {
  const _QuickStatusStrip();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final feedingState = ref.watch(feedingTimerProvider);
    final lastRecordAsync = ref.watch(lastFeedRecordProvider);
    final now = ref.watch(reminderNowProvider).value ?? DateTime.now();
    final sleepState = ref.watch(sleepTimerProvider);
    final sleepElapsed = ref.watch(sleepTimerProvider.notifier).elapsedTime;

    final lastFeedText = lastRecordAsync.when(
      data: (record) {
        if (record == null) return '暂无记录';
        final diff = now.difference(record.endTime);
        return _formatAgo(diff);
      },
      loading: () => '加载中…',
      error: (e, s) => '—',
    );

    final sleepText = sleepState is SleepTimerStateSleeping
        ? '已睡眠 ${_formatDurationShort(sleepElapsed)}'
        : '暂无睡眠';

    final feedingText = feedingState is FeedingTimerStateFeeding ? '喂奶进行中' : '暂无喂奶';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey[850]!, width: 1),
      ),
      child: Column(
        children: [
          _StatusRow(
            title: '🍼 上次喂奶',
            value: lastFeedText,
            valueColor: Colors.white,
          ),
          const SizedBox(height: 8),
          _StatusRow(
            title: '😴 睡眠状态',
            value: sleepText,
            valueColor: sleepState is SleepTimerStateSleeping ? Colors.indigo[200]! : Colors.white70,
          ),
          const SizedBox(height: 8),
          _StatusRow(
            title: '🍼 喂奶状态',
            value: feedingText,
            valueColor: feedingState is FeedingTimerStateFeeding ? Colors.red[300]! : Colors.white70,
          ),
        ],
      ),
    );
  }

  String _formatAgo(Duration diff) {
    if (diff.isNegative) return '刚刚';
    if (diff.inSeconds < 60) return '刚刚';
    if (diff.inMinutes < 60) return '${diff.inMinutes}分钟前';
    if (diff.inHours < 24) return '${diff.inHours}小时前';
    return '${diff.inDays}天前';
  }

  String _formatDurationShort(Duration duration) {
    final totalMinutes = duration.inMinutes;
    if (totalMinutes < 1) return '刚开始';
    final hours = totalMinutes ~/ 60;
    final minutes = totalMinutes % 60;
    if (hours > 0) {
      if (minutes > 0) return '${hours}h ${minutes}m';
      return '${hours}h';
    }
    return '${minutes}分钟';
  }
}

class _StatusRow extends StatelessWidget {
  final String title;
  final String value;
  final Color valueColor;

  const _StatusRow({
    required this.title,
    required this.value,
    required this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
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
          style: TextStyle(
            color: valueColor,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }
}

class _MainButton extends ConsumerWidget {
  final FeedingTimerState timerState;
  final VoidCallback onStopFeeding;

  const _MainButton({
    required this.timerState,
    required this.onStopFeeding,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        if (timerState is FeedingTimerStateFeeding) ...[
          Consumer(
            builder: (context, ref, child) {
              final formattedTime = ref.watch(feedingTimerProvider.notifier).formattedElapsedTime;
              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                child: Text(
                  formattedTime,
                  style: const TextStyle(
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
        Center(
          child: GestureDetector(
            onTap: () {
              if (timerState is FeedingTimerStateIdle) {
                HapticFeedback.lightImpact();
                ref.read(feedingTimerProvider.notifier).startFeeding();
              } else if (timerState is FeedingTimerStateFeeding) {
                HapticFeedback.mediumImpact();
                onStopFeeding();
              }
            },
            child: Container(
              width: MediaQuery.of(context).size.width * 0.8,
              height: 140,
              decoration: BoxDecoration(
                color: timerState is FeedingTimerStateFeeding ? Colors.red[900] : Colors.blue[900],
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: (timerState is FeedingTimerStateFeeding ? Colors.red : Colors.blue).withOpacity(0.3),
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
                      timerState is FeedingTimerStateFeeding ? Icons.stop_circle : Icons.play_circle_fill,
                      color: Colors.white,
                      size: 36,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      timerState is FeedingTimerStateFeeding ? '结束喂奶' : '开始喂奶',
                      style: const TextStyle(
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
                            style: const TextStyle(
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
}
