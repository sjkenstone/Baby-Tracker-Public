import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../provider/feeding_provider.dart';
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
          if (isActive)
            Consumer(
              builder: (context, ref, child) {
                final timerState = ref.watch(feedingTimerProvider);
                return _MainButton(timerState: timerState, onStopFeeding: onStopFeeding);
              },
            ),
          const Spacer(),
        ],
      ),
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
                ref.read(feedingTimerProvider.notifier).startFeeding();
              } else if (timerState is FeedingTimerStateFeeding) {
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

