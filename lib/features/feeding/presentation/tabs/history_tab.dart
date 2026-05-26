import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../provider/feeding_provider.dart';
import '../../widget/timeline_widget.dart';
import '../../../sleep/presentation/widgets/sleep_timeline_list.dart';
import '../../../sleep/provider/sleep_provider.dart';
import '../widgets/tab_header.dart';

class HistoryTab extends ConsumerWidget {
  const HistoryTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TabHeader(title: '历史'),
                SizedBox(height: 12),
              ],
            ),
          ),
          SliverToBoxAdapter(
            child: Consumer(
              builder: (context, ref, child) {
                final feedRecords = ref.watch(feedRecordsProvider);
                return feedRecords.when(
                  data: (records) => TimelineWidget(
                    records: records,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                  ),
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 24),
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  ),
                  error: (error, stack) => const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 24),
                      child: Text(
                        '加载失败',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: 20),
          ),
          const SliverToBoxAdapter(
            child: Text(
              '睡眠',
              style: TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: 12),
          ),
          SliverToBoxAdapter(
            child: Consumer(
              builder: (context, ref, child) {
                final sleepRecords = ref.watch(sleepRecordsProvider);
                return sleepRecords.when(
                  data: (records) => SleepTimelineList(
                    records: records,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                  ),
                  loading: () => const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: CircularProgressIndicator(color: Colors.white),
                    ),
                  ),
                  error: (error, stack) => const Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: 12),
                      child: Text(
                        '加载失败',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: 80),
          ),
        ],
      ),
    );
  }
}
