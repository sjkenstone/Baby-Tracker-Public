import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../provider/feeding_provider.dart';
import 'sheets/manual_add_bottom_sheet.dart';
import 'sheets/quick_actions_sheet.dart';
import 'sheets/stop_feeding_bottom_sheet.dart';
import 'tabs/dashboard_tab.dart';
import 'tabs/feed_tab.dart';
import 'tabs/history_tab.dart';

class FeedingHomeScaffold extends ConsumerStatefulWidget {
  const FeedingHomeScaffold({super.key});

  @override
  ConsumerState<FeedingHomeScaffold> createState() => _FeedingHomeScaffoldState();
}

class _FeedingHomeScaffoldState extends ConsumerState<FeedingHomeScaffold> {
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
            const DashboardTab(),
            FeedTab(
              isActive: _currentIndex == 1,
              onManualAdd: () => _showManualAddBottomSheet(context),
              onStopFeeding: () => _showStopFeedingBottomSheet(context),
            ),
            const HistoryTab(),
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
        return QuickActionsSheet(
          onStartFeeding: () {
            setState(() {
              _currentIndex = 1;
            });
          },
          onManualAdd: () => _showManualAddBottomSheet(this.context),
        );
      },
    );
  }

  void _showManualAddBottomSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      isScrollControlled: true,
      builder: (context) {
        return ManualAddBottomSheet(ref: ref);
      },
    );
  }

  void _showStopFeedingBottomSheet(BuildContext context) {
    final timerNotifier = ref.read(feedingTimerProvider.notifier);
    timerNotifier.prepareStop();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.grey[900],
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      isScrollControlled: true,
      builder: (context) {
        return StopFeedingBottomSheet(ref: ref);
      },
    ).whenComplete(() {
      timerNotifier.resumeAfterStopCanceled();
    });
  }
}

