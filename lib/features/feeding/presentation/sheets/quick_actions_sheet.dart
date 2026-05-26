import 'package:flutter/material.dart';

class QuickActionsSheet extends StatelessWidget {
  final VoidCallback onStartFeeding;
  final VoidCallback onManualAdd;
  final VoidCallback onStartSleep;

  const QuickActionsSheet({
    super.key,
    required this.onStartFeeding,
    required this.onManualAdd,
    required this.onStartSleep,
  });

  @override
  Widget build(BuildContext context) {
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
              onStartFeeding();
            },
          ),
          ListTile(
            leading: const Icon(Icons.bedtime_outlined, color: Colors.white),
            title: const Text(
              '开始睡眠',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            onTap: () {
              Navigator.of(context).pop();
              onStartSleep();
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
              onManualAdd();
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}
