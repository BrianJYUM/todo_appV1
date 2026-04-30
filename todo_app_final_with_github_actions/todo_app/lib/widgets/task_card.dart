import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_slidable/flutter_slidable.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';
import '../screens/add_task_screen.dart';

class TaskCard extends StatelessWidget {
  final Task task;

  const TaskCard({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    final provider = context.read<TaskProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 5),
      child: Slidable(
        key: ValueKey(task.id),
        endActionPane: ActionPane(
          motion: const DrawerMotion(),
          extentRatio: 0.25,
          children: [
            SlidableAction(
              onPressed: (_) {
                HapticFeedback.mediumImpact();
                provider.deleteTask(task.id);
              },
              backgroundColor: const Color(0xFFFF3B30),
              foregroundColor: Colors.white,
              icon: Icons.delete_rounded,
              label: '刪除',
              borderRadius: const BorderRadius.only(
                topRight: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
            ),
          ],
        ),
        child: GestureDetector(
          onTap: () => AddTaskScreen.show(context, task: task),
          onLongPress: () => _showContextMenu(context, provider, isDark),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(16),
              boxShadow: isDark ? [] : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.06),
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildCheckCircle(context, provider),
                  const SizedBox(width: 12),
                  Expanded(child: _buildContent(isDark)),
                  const SizedBox(width: 8),
                  _buildCategoryBadge(isDark),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckCircle(BuildContext context, TaskProvider provider) {
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        provider.toggleTask(task.id);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: task.isCompleted
              ? const Color(0xFF007AFF)
              : Colors.transparent,
          border: Border.all(
            color: task.isCompleted
                ? const Color(0xFF007AFF)
                : const Color(0xFFD1D1D6),
            width: 2,
          ),
        ),
        child: task.isCompleted
            ? const Icon(Icons.check_rounded,
                size: 16, color: Colors.white)
            : null,
      ),
    );
  }

  Widget _buildContent(bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          task.title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: task.isCompleted
                ? (isDark ? const Color(0xFF48484A) : const Color(0xFFC7C7CC))
                : (isDark ? Colors.white : const Color(0xFF1C1C1E)),
            decoration:
                task.isCompleted ? TextDecoration.lineThrough : null,
            decorationColor: isDark ? const Color(0xFF48484A) : const Color(0xFFC7C7CC),
          ),
        ),
        if (task.description != null && task.description!.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            task.description!,
            style: TextStyle(
              fontSize: 13,
              color: task.isCompleted
                  ? (isDark ? const Color(0xFF3A3A3C) : const Color(0xFFD1D1D6))
                  : (isDark ? const Color(0xFF8E8E93) : const Color(0xFF8E8E93)),
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
        if (task.dueDate != null) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.access_time_rounded,
                size: 12,
                color: _dueDateColor(isDark),
              ),
              const SizedBox(width: 4),
              Text(
                _formatDueDate(),
                style: TextStyle(
                  fontSize: 12,
                  color: _dueDateColor(isDark),
                  fontWeight: FontWeight.w500,
                ),
              ),
              if (task.repeatRule != RepeatRule.none) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.repeat_rounded,
                  size: 12,
                  color: const Color(0xFF8E8E93),
                ),
                const SizedBox(width: 2),
                Text(
                  task.repeatRule.displayName,
                  style: const TextStyle(
                    fontSize: 12,
                    color: Color(0xFF8E8E93),
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildCategoryBadge(bool isDark) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: _categoryColor().withOpacity(isDark ? 0.2 : 0.12),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        task.category.emoji,
        style: const TextStyle(fontSize: 14),
      ),
    );
  }

  Color _categoryColor() {
    switch (task.category) {
      case TaskCategory.work:
        return const Color(0xFF007AFF);
      case TaskCategory.shopping:
        return const Color(0xFF34C759);
      case TaskCategory.health:
        return const Color(0xFFFF2D55);
      case TaskCategory.personal:
        return const Color(0xFFFF9500);
      case TaskCategory.other:
        return const Color(0xFF8E8E93);
    }
  }

  Color _dueDateColor(bool isDark) {
    if (task.isCompleted) return isDark ? const Color(0xFF48484A) : const Color(0xFFD1D1D6);
    if (task.dueDate == null) return const Color(0xFF8E8E93);
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(
        task.dueDate!.year, task.dueDate!.month, task.dueDate!.day);
    if (due.isBefore(today)) return const Color(0xFFFF453A); // iOS Dark Red
    if (due == today) return const Color(0xFFFF9F0A); // iOS Dark Orange
    return const Color(0xFF8E8E93);
  }

  String _formatDueDate() {
    if (task.dueDate == null) return '';
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final due = DateTime(
        task.dueDate!.year, task.dueDate!.month, task.dueDate!.day);
    if (due == today) return '今天';
    if (due == today.add(const Duration(days: 1))) return '明天';
    if (due == today.subtract(const Duration(days: 1))) return '昨天';
    return DateFormat('M月d日').format(task.dueDate!);
  }

  void _showContextMenu(BuildContext context, TaskProvider provider, bool isDark) {
    HapticFeedback.mediumImpact();
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        margin: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1C1C1E) : Colors.white,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 8),
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF3A3A3C) : const Color(0xFFD1D1D6),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                task.title,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: isDark ? Colors.white : const Color(0xFF1C1C1E),
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Divider(height: 1, color: isDark ? const Color(0xFF38383A) : const Color(0xFFF2F2F7)),
            ListTile(
              leading: Icon(
                task.isCompleted
                    ? Icons.radio_button_unchecked_rounded
                    : Icons.check_circle_rounded,
                color: const Color(0xFF0A84FF),
              ),
              title: const Text(
                '標記為完成',
                style: TextStyle(color: Color(0xFF0A84FF)),
              ),
              onTap: () {
                Navigator.pop(context);
                provider.toggleTask(task.id);
              },
            ),
            Divider(height: 1, color: isDark ? const Color(0xFF38383A) : const Color(0xFFF2F2F7)),
            ListTile(
              leading: const Icon(Icons.delete_rounded,
                  color: Color(0xFFFF453A)),
              title: const Text(
                '刪除任務',
                style: TextStyle(color: Color(0xFFFF453A)),
              ),
              onTap: () {
                Navigator.pop(context);
                provider.deleteTask(task.id);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}
