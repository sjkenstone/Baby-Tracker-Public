import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../provider/feeding_provider.dart';
import '../../widget/timeline_widget.dart';
import '../../../sleep/presentation/widgets/sleep_timeline_list.dart';
import '../../../sleep/provider/sleep_provider.dart';
import '../widgets/tab_header.dart';
import 'history_filter_provider.dart';

class HistoryTab extends ConsumerWidget {
  const HistoryTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(historyFilterProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const TabHeader(title: '历史'),
                const SizedBox(height: 12),
                _HistoryFilterChips(
                  value: filter,
                  onChanged: (next) => ref.read(historyFilterProvider.notifier).state = next,
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
          if (filter != HistoryFilter.sleep)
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
          if (filter == HistoryFilter.all) ...[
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
          ],
          if (filter != HistoryFilter.feeding)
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

class _HistoryFilterChips extends StatelessWidget {
  final HistoryFilter value;
  final ValueChanged<HistoryFilter> onChanged;

  const _HistoryFilterChips({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        _buildChip(label: '全部', selected: value == HistoryFilter.all, onTap: () => onChanged(HistoryFilter.all)),
        _buildChip(label: '喂奶', selected: value == HistoryFilter.feeding, onTap: () => onChanged(HistoryFilter.feeding)),
        _buildChip(label: '睡眠', selected: value == HistoryFilter.sleep, onTap: () => onChanged(HistoryFilter.sleep)),
      ],
    );
  }

  Widget _buildChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return FilterChip(
      selected: selected,
      onSelected: (_) => onTap(),
      label: Text(
        label,
        style: TextStyle(
          color: selected ? Colors.white : Colors.white70,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      backgroundColor: Colors.grey[850],
      selectedColor: Colors.blue[800],
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: selected ? Colors.blue[300]! : Colors.grey[800]!,
        width: 1,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }
}
