import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../model/feed_record.dart';
import '../provider/feeding_provider.dart';

class TimelineWidget extends ConsumerWidget {
  final List<FeedRecord> records;

  const TimelineWidget({
    super.key,
    required this.records,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (records.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.restaurant,
              color: Colors.grey[700],
              size: 64,
            ),
            const SizedBox(height: 16),
            Text(
              '暂无喂养记录',
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '点击"开始喂奶"记录第一次喂养',
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 14,
              ),
            ),
          ],
        ),
      );
    }

    final sortedRecords = [...records]
      ..sort((a, b) => b.startTime.compareTo(a.startTime));

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final grouped = <DateTime, List<FeedRecord>>{};
    for (final record in sortedRecords) {
      final dayKey = DateTime(
        record.startTime.year,
        record.startTime.month,
        record.startTime.day,
      );
      (grouped[dayKey] ??= <FeedRecord>[]).add(record);
    }

    final dayKeys = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    final items = <_TimelineListItem>[];
    var runningIndex = 0;
    for (final dayKey in dayKeys) {
      items.add(_TimelineListItemHeader(dayKey));
      final dayRecords = grouped[dayKey]!;
      for (final record in dayRecords) {
        runningIndex += 1;
        items.add(_TimelineListItemRecord(record: record, displayIndex: runningIndex));
      }
    }

    return ListView.builder(
      padding: const EdgeInsets.only(bottom: 20),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        if (item is _TimelineListItemHeader) {
          return _buildSectionHeader(today: today, dayKey: item.dayKey);
        }
        final recordItem = item as _TimelineListItemRecord;
        return _buildTimelineItem(
          context,
          ref,
          recordItem.record,
          recordItem.displayIndex,
          today,
        );
      },
    );
  }

  Widget _buildSectionHeader({required DateTime today, required DateTime dayKey}) {
    final title = _formatSectionTitle(today: today, dayKey: dayKey);
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              height: 1,
              color: Colors.grey[850],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineItem(
    BuildContext context,
    WidgetRef ref,
    FeedRecord record,
    int displayIndex,
    DateTime today,
  ) {
    final typeLabel = _formatFeedingTypeLabel(record.feedingType);
    final notesText = record.notes?.trim().isEmpty ?? true ? null : record.notes!.trim();
    final dateLine = _formatCardDateLine(today: today, time: record.startTime);

    return GestureDetector(
      onLongPress: () {
        _showDeleteConfirmationDialog(context, ref, record);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Colors.grey[800]!,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            _buildIndexIndicator(displayIndex),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dateLine,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${record.formattedStartTime} - ${record.formattedEndTime}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 84),
                            child: Text(
                              _formatDurationCompact(record.duration),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              softWrap: false,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                color: Colors.blue[300],
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            onPressed: () {
                              _showMoreMenu(context, ref, record);
                            },
                            icon: const Icon(
                              Icons.more_vert,
                              color: Colors.white70,
                              size: 20,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 40,
                              minHeight: 40,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  if (typeLabel != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      typeLabel,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  _buildDurationBar(record.duration),
                  const SizedBox(height: 4),
                  Text(
                    _getTimeAgo(record.startTime),
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 12,
                    ),
                  ),
                  if (notesText != null) ...[
                    const SizedBox(height: 6),
                    Text(
                      notesText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.grey[500],
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIndexIndicator(int index) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        color: Colors.blue[900],
        shape: BoxShape.circle,
      ),
      child: Center(
        child: Text(
          '$index',
          style: TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildDurationBar(Duration duration) {
    final totalMinutes = duration.inMinutes;
    final maxMinutes = 60;
    final percentage = totalMinutes / maxMinutes;
    final clampedPercentage = percentage > 1.0 ? 1.0 : percentage;

    return Container(
      height: 6,
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(3),
      ),
      child: FractionallySizedBox(
        alignment: Alignment.centerLeft,
        widthFactor: clampedPercentage,
        child: Container(
          decoration: BoxDecoration(
            color: _getDurationColor(totalMinutes),
            borderRadius: BorderRadius.circular(3),
          ),
        ),
      ),
    );
  }

  Color _getDurationColor(int minutes) {
    if (minutes < 10) return Colors.red[400]!;
    if (minutes < 20) return Colors.orange[400]!;
    if (minutes < 30) return Colors.yellow[400]!;
    if (minutes < 40) return Colors.green[400]!;
    return Colors.blue[400]!;
  }

  String _getTimeAgo(DateTime time) {
    final now = DateTime.now();
    final difference = now.difference(time);

    if (difference.inMinutes < 1) {
      return '刚刚';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}分钟前';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}小时前';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}天前';
    } else {
      return '${difference.inDays ~/ 7}周前';
    }
  }

  String _formatSectionTitle({required DateTime today, required DateTime dayKey}) {
    final yesterday = today.subtract(const Duration(days: 1));
    if (_isSameDay(dayKey, today)) return 'Today';
    if (_isSameDay(dayKey, yesterday)) return 'Yesterday';
    return DateFormat('MMM d').format(dayKey);
  }

  String _formatCardDateLine({required DateTime today, required DateTime time}) {
    final dayKey = DateTime(time.year, time.month, time.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final timeText = DateFormat('h:mm a').format(time);
    if (_isSameDay(dayKey, today)) return 'Today · $timeText';
    if (_isSameDay(dayKey, yesterday)) return 'Yesterday · $timeText';
    return '${DateFormat('MMM d, yyyy').format(time)} · $timeText';
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  String _formatDurationCompact(Duration duration) {
    final totalSeconds = duration.inSeconds.abs();
    final hours = totalSeconds ~/ 3600;
    final minutes = (totalSeconds % 3600) ~/ 60;
    final seconds = totalSeconds % 60;

    if (hours > 0) {
      if (minutes > 0) return '${hours}h ${minutes}m';
      return '${hours}h';
    }
    if (minutes > 0) {
      if (seconds > 0) return '${minutes}m ${seconds}s';
      return '${minutes}m';
    }
    return '${seconds}s';
  }

  String? _formatFeedingTypeLabel(String? feedingType) {
    final type = feedingType?.trim();
    if (type == null || type.isEmpty) return null;
    if (type == '配方奶') return '🍼 配方奶';
    if (type == '泵出母乳') return '🧴 泵出母乳';
    if (type == '母乳') return '🤱 母乳';
    return type;
  }

  Future<void> _showDeleteConfirmationDialog(BuildContext context, WidgetRef ref, FeedRecord record) async {
    return showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.grey[900],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Text(
            '删除记录',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            '确定要删除这条喂奶记录吗？\n\n${record.formattedStartTime} - ${record.formattedEndTime}\n${record.formattedDuration}',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                '取消',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await _deleteRecord(ref, record);
              },
              style: TextButton.styleFrom(
                backgroundColor: Colors.red[900],
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              ),
              child: Text(
                '删除',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> _deleteRecord(WidgetRef ref, FeedRecord record) async {
    try {
      final repository = ref.read(feedingRepositoryProvider);
      await repository.deleteRecord(record.id);
      // Riverpod会自动刷新UI，因为feedRecordsProvider会监听Repository的变化
    } catch (error) {
      // 在实际应用中，这里应该显示错误提示
      print('删除记录失败: $error');
    }
  }

  Future<void> _showMoreMenu(BuildContext context, WidgetRef ref, FeedRecord record) async {
    await showModalBottomSheet<void>(
      context: context,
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
                  _showEditBottomSheet(context, ref, record);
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
                onTap: () {
                  Navigator.of(context).pop();
                  _showDeleteConfirmationDialog(context, ref, record);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  void _showEditBottomSheet(BuildContext context, WidgetRef ref, FeedRecord record) {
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
        return _EditRecordBottomSheet(ref: ref, record: record);
      },
    );
  }
}

sealed class _TimelineListItem {
  const _TimelineListItem();
}

class _TimelineListItemHeader extends _TimelineListItem {
  final DateTime dayKey;

  const _TimelineListItemHeader(this.dayKey);
}

class _TimelineListItemRecord extends _TimelineListItem {
  final FeedRecord record;
  final int displayIndex;

  const _TimelineListItemRecord({required this.record, required this.displayIndex});
}

class _EditRecordBottomSheet extends ConsumerStatefulWidget {
  final WidgetRef ref;
  final FeedRecord record;

  const _EditRecordBottomSheet({
    required this.ref,
    required this.record,
  });

  @override
  ConsumerState<_EditRecordBottomSheet> createState() => _EditRecordBottomSheetState();
}

class _EditRecordBottomSheetState extends ConsumerState<_EditRecordBottomSheet> {
  late DateTime _startTime;
  late DateTime _endTime;
  bool _isSaving = false;
  String _selectedFeedingType = '母乳';
  final TextEditingController _notesController = TextEditingController();
  final List<String> _quickNotes = const ['吐奶', '边吃边睡', '吃得少'];

  @override
  void initState() {
    super.initState();
    _startTime = widget.record.startTime;
    _endTime = widget.record.endTime;
    _selectedFeedingType = (widget.record.feedingType == null || widget.record.feedingType!.trim().isEmpty)
        ? '母乳'
        : widget.record.feedingType!.trim();
    _notesController.text = widget.record.notes ?? '';
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickStartTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_startTime),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.blue,
              onPrimary: Colors.white,
              surface: Colors.grey,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null) return;

    setState(() {
      _startTime = DateTime(
        _startTime.year,
        _startTime.month,
        _startTime.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> _pickEndTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_endTime),
      builder: (BuildContext context, Widget? child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Colors.blue,
              onPrimary: Colors.white,
              surface: Colors.grey,
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null) return;

    setState(() {
      _endTime = DateTime(
        _endTime.year,
        _endTime.month,
        _endTime.day,
        picked.hour,
        picked.minute,
      );
    });
  }

  Future<void> _save() async {
    if (_isSaving) return;
    setState(() {
      _isSaving = true;
    });

    try {
      final now = DateTime.now();
      if (_startTime.isAfter(now) || _endTime.isAfter(now)) {
        _showError('时间不能是未来时间');
        return;
      }
      if (!_endTime.isAfter(_startTime)) {
        _showError('结束时间必须晚于开始时间');
        return;
      }

      final updated = FeedRecord(
        id: widget.record.id,
        startTime: _startTime,
        endTime: _endTime,
        duration: _endTime.difference(_startTime),
        feedSide: widget.record.feedSide,
        feedingType: _selectedFeedingType,
        notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
      );

      final repository = widget.ref.read(feedingRepositoryProvider);
      await repository.updateRecord(updated);

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      _showError('保存失败: $error');
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red[900],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final duration = _endTime.isAfter(_startTime)
        ? _endTime.difference(_startTime)
        : Duration.zero;
    final durationText = duration.inMinutes > 0 ? '${duration.inMinutes} min' : '<1 min';

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: 20 + MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[700],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            '编辑记录',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: _pickStartTime,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '开始时间',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('HH:mm').format(_startTime),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.access_time,
                    color: Colors.blue[300],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _pickEndTime,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[800],
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '结束时间',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('HH:mm').format(_endTime),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Icon(
                    Icons.access_time,
                    color: Colors.blue[300],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '时长自动计算：$durationText',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            '类型',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildTypeChip('母乳'),
              _buildTypeChip('配方奶'),
              _buildTypeChip('泵出母乳'),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _notesController,
            maxLines: 1,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
            decoration: InputDecoration(
              hintText: '添加备注...',
              hintStyle: TextStyle(
                color: Colors.white54,
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
              filled: true,
              fillColor: Colors.grey[800],
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 12,
              ),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _quickNotes.map((tag) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _notesController.text = tag;
                    _notesController.selection = TextSelection.fromPosition(
                      TextPosition(offset: _notesController.text.length),
                    );
                  });
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey[850],
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.grey[800]!, width: 1),
                  ),
                  child: Text(
                    tag,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: _isSaving
                      ? null
                      : () {
                          Navigator.of(context).pop();
                        },
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Colors.grey[800],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    '取消',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextButton(
                  onPressed: _isSaving ? null : _save,
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    backgroundColor: Colors.blue[800],
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text(
                          '保存',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTypeChip(String label) {
    final isSelected = _selectedFeedingType == label;
    return FilterChip(
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          _selectedFeedingType = label;
        });
      },
      label: Text(
        label,
        style: TextStyle(
          color: isSelected ? Colors.white : Colors.white70,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
      backgroundColor: Colors.grey[850],
      selectedColor: Colors.blue[800],
      checkmarkColor: Colors.white,
      side: BorderSide(
        color: isSelected ? Colors.blue[300]! : Colors.grey[800]!,
        width: 1,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
    );
  }
}
