import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/feed_record.dart';
import '../presentation/timeline/timeline_list.dart';

class TimelineWidget extends ConsumerWidget {
  final List<FeedRecord> records;

  const TimelineWidget({
    super.key,
    required this.records,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return TimelineList(records: records);
  }
}
