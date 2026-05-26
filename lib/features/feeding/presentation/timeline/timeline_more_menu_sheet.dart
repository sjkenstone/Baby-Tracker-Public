import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../model/feed_record.dart';
import 'edit_record_bottom_sheet.dart';

Future<void> showTimelineMoreMenu({
  required BuildContext context,
  required WidgetRef ref,
  required FeedRecord record,
  required Future<void> Function() onDelete,
}) async {
  final parentContext = context;
  await showModalBottomSheet<void>(
    context: parentContext,
    backgroundColor: Colors.grey[900],
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(
        top: Radius.circular(24),
      ),
    ),
    builder: (context) {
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
              leading: const Icon(Icons.edit_outlined, color: Colors.white),
              title: const Text(
                '编辑',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              onTap: () {
                Navigator.of(context).pop();
                showModalBottomSheet<void>(
                  context: parentContext,
                  backgroundColor: Colors.grey[900],
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(24),
                    ),
                  ),
                  isScrollControlled: true,
                  builder: (context) {
                    return EditRecordBottomSheet(ref: ref, record: record);
                  },
                );
              },
            ),
            ListTile(
              leading: Icon(Icons.delete_outline, color: Colors.red[300]),
              title: Text(
                '删除',
                style: TextStyle(
                  color: Colors.red[300],
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                ),
              ),
              onTap: () async {
                Navigator.of(context).pop();
                await onDelete();
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      );
    },
  );
}

