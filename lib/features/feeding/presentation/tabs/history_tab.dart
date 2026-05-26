import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../provider/feeding_provider.dart';
import '../../widget/timeline_widget.dart';
import '../widgets/tab_header.dart';

class HistoryTab extends ConsumerWidget {
  const HistoryTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const TabHeader(title: '历史'),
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
                  error: (error, stack) => const Center(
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
}

