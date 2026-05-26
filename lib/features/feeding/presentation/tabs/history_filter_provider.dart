import 'package:flutter_riverpod/flutter_riverpod.dart';

enum HistoryFilter {
  all,
  feeding,
  sleep,
}

final historyFilterProvider = StateProvider<HistoryFilter>((ref) {
  return HistoryFilter.all;
});

