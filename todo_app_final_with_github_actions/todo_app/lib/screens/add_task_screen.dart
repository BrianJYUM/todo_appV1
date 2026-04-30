import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../models/task.dart';
import '../providers/task_provider.dart';

class AddTaskScreen extends StatefulWidget {
  final Task? taskToEdit;

  const AddTaskScreen({super.key, this.taskToEdit});

  static Future<void> show(BuildContext context, {Task? task}) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddTaskScreen(taskToEdit: task),
    );
  }

  @override
  State<AddTaskScreen> createState() => _AddTaskScreenState();
}

class _AddTaskScreenState extends State<AddTaskScreen> {
  late TextEditingController _titleController;
  late TextEditingController _descController;
  final _titleFocus = FocusNode();

  late TaskCategory _selectedCategory;
  late RepeatRule _selectedRepeat;
  DateTime? _selectedDate;
  TimeOfDay? _selectedTime;
  bool _hasReminder = false;

  bool get isEditing => widget.taskToEdit != null;

  @override
  void initState() {
    super.initState();
    
    _titleController = TextEditingController(text: widget.taskToEdit?.title ?? '');
    _descController = TextEditingController(text: widget.taskToEdit?.description ?? '');
    _selectedCategory = widget.taskToEdit?.category ?? TaskCategory.personal;
    _selectedRepeat = widget.taskToEdit?.repeatRule ?? RepeatRule.none;
    
    if (widget.taskToEdit?.dueDate != null) {
      _hasReminder = true;
      _selectedDate = widget.taskToEdit!.dueDate;
      _selectedTime = TimeOfDay.fromDateTime(widget.taskToEdit!.dueDate!);
    } else {
      _selectedDate = DateTime.now();
      _selectedTime = TimeOfDay.now();
    }

    if (isEditing) {
      _titleController.selection = TextSelection.fromPosition(
        TextPosition(offset: _titleController.text.length),
      );
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _titleFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final backgroundColor = isDark ? const Color(0xFF1C1C1E) : const Color(0xFFF2F2F7);
    final cardColor = isDark ? const Color(0xFF2C2C2E) : Colors.white;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          _buildHandleBar(isDark),
          _buildHeader(isDark),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildInputCard(cardColor, isDark),
                  const SizedBox(height: 24),
                  _buildSectionTitle('分類'),
                  _buildCategoryGrid(cardColor, isDark),
                  const SizedBox(height: 24),
                  _buildSectionTitle('提醒設定'),
                  _buildReminderCard(cardColor, isDark),
                  if (isEditing) ...[
                    const SizedBox(height: 32),
                    _buildDeleteButton(cardColor, isDark),
                  ],
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHandleBar(bool isDark) {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        width: 36,
        height: 5,
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF3A3A3C) : const Color(0xFFD1D1D6),
          borderRadius: BorderRadius.circular(2.5),
        ),
      ),
    );
  }

  Widget _buildHeader(bool isDark) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('取消', style: TextStyle(fontSize: 17, color: isDark ? const Color(0xFF0A84FF) : const Color(0xFF007AFF))),
          ),
          Text(
            isEditing ? '編輯任務' : '新增任務',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w600, color: isDark ? Colors.white : Colors.black),
          ),
          TextButton(
            onPressed: _canSave() ? _saveTask : null,
            child: Text(
              isEditing ? '儲存' : '完成',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: _canSave() 
                    ? (isDark ? const Color(0xFF0A84FF) : const Color(0xFF007AFF)) 
                    : (isDark ? const Color(0xFF48484A) : const Color(0xFFC7C7CC)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: Color(0xFF8E8E93),
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _buildInputCard(Color cardColor, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          TextField(
            controller: _titleController,
            focusNode: _titleFocus,
            onChanged: (_) => setState(() {}),
            autofocus: !isEditing,
            style: TextStyle(fontSize: 17, color: isDark ? Colors.white : Colors.black),
            decoration: InputDecoration(
              hintText: '任務名稱',
              hintStyle: const TextStyle(color: Color(0xFF8E8E93)),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.all(16),
              suffixIcon: _titleController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.cancel, color: Color(0xFF8E8E93), size: 20),
                      onPressed: () => setState(() => _titleController.clear()),
                    )
                  : null,
            ),
          ),
          Divider(height: 1, indent: 16, color: isDark ? const Color(0xFF38383A) : const Color(0xFFF2F2F7)),
          TextField(
            controller: _descController,
            maxLines: 3,
            minLines: 1,
            style: TextStyle(fontSize: 15, color: isDark ? const Color(0xFFEBEBF5) : Colors.black),
            decoration: const InputDecoration(
              hintText: '備註',
              hintStyle: TextStyle(color: Color(0xFF8E8E93)),
              border: InputBorder.none,
              contentPadding: EdgeInsets.all(16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryGrid(Color cardColor, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Wrap(
        spacing: 10,
        runSpacing: 10,
        children: TaskCategory.values.map((cat) {
          final isSelected = _selectedCategory == cat;
          return GestureDetector(
            onTap: () {
              HapticFeedback.selectionClick();
              setState(() => _selectedCategory = cat);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: isSelected 
                    ? (isDark ? const Color(0xFF0A84FF) : const Color(0xFF007AFF)) 
                    : (isDark ? const Color(0xFF3A3A3C) : const Color(0xFFF2F2F7)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${cat.emoji} ${cat.displayName}',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white : (isDark ? const Color(0xFFEBEBF5) : const Color(0xFF3C3C43)),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildReminderCard(Color cardColor, bool isDark) {
    return Container(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          ListTile(
            leading: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: const Color(0xFFFF453A).withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.notifications_active_rounded, color: Color(0xFFFF453A), size: 20),
            ),
            title: Text('提醒我', style: TextStyle(fontSize: 16, color: isDark ? Colors.white : Colors.black)),
            trailing: Switch.adaptive(
              value: _hasReminder,
              activeColor: const Color(0xFF30D158),
              onChanged: (val) {
                HapticFeedback.lightImpact();
                setState(() => _hasReminder = val);
              },
            ),
          ),
          if (_hasReminder) ...[
            Divider(height: 1, indent: 56, color: isDark ? const Color(0xFF38383A) : const Color(0xFFF2F2F7)),
            _buildSettingRow(
              isDark: isDark,
              icon: Icons.calendar_today_rounded,
              iconColor: const Color(0xFFFF9F0A),
              title: '日期',
              value: DateFormat('yyyy年M月d日').format(_selectedDate!),
              onTap: _pickDate,
            ),
            Divider(height: 1, indent: 56, color: isDark ? const Color(0xFF38383A) : const Color(0xFFF2F2F7)),
            _buildSettingRow(
              isDark: isDark,
              icon: Icons.access_time_rounded,
              iconColor: const Color(0xFF0A84FF),
              title: '時間',
              value: _selectedTime!.format(context),
              onTap: _pickTime,
            ),
            Divider(height: 1, indent: 56, color: isDark ? const Color(0xFF38383A) : const Color(0xFFF2F2F7)),
            _buildRepeatPicker(isDark),
          ],
        ],
      ),
    );
  }

  Widget _buildSettingRow({
    required bool isDark,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String value,
    required VoidCallback onTap,
  }) {
    return ListTile(
      onTap: onTap,
      leading: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: iconColor.withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: iconColor, size: 20),
      ),
      title: Text(title, style: TextStyle(fontSize: 16, color: isDark ? Colors.white : Colors.black)),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(value, style: TextStyle(color: isDark ? const Color(0xFF0A84FF) : const Color(0xFF007AFF), fontSize: 15)),
          const Icon(Icons.chevron_right_rounded, color: Color(0xFF8E8E93), size: 20),
        ],
      ),
    );
  }

  Widget _buildRepeatPicker(bool isDark) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: const Color(0xFF5E5CE6).withOpacity(0.1),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.repeat_rounded, color: Color(0xFF5E5CE6), size: 20),
      ),
      title: Text('重複', style: TextStyle(fontSize: 16, color: isDark ? Colors.white : Colors.black)),
      trailing: DropdownButton<RepeatRule>(
        value: _selectedRepeat,
        underline: const SizedBox(),
        dropdownColor: isDark ? const Color(0xFF2C2C2E) : Colors.white,
        icon: const Icon(Icons.chevron_right_rounded, color: Color(0xFF8E8E93), size: 20),
        onChanged: (val) {
          if (val != null) setState(() => _selectedRepeat = val);
        },
        items: RepeatRule.values.map((rule) {
          return DropdownMenuItem(
            value: rule,
            child: Text(rule.displayName, style: TextStyle(color: isDark ? const Color(0xFF0A84FF) : const Color(0xFF007AFF), fontSize: 15)),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildDeleteButton(Color cardColor, bool isDark) {
    return Center(
      child: TextButton.icon(
        onPressed: _confirmDelete,
        icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFFF453A)),
        label: const Text('刪除此任務', style: TextStyle(color: Color(0xFFFF453A), fontSize: 16, fontWeight: FontWeight.w600)),
        style: TextButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          backgroundColor: cardColor,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
      ),
    );
  }

  bool _canSave() => _titleController.text.trim().isNotEmpty;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  void _confirmDelete() {
    showAdaptiveDialog(
      context: context,
      builder: (context) => AlertDialog.adaptive(
        title: const Text('刪除任務'),
        content: const Text('確定要刪除這個任務嗎？此動作無法復原。'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('取消')),
          TextButton(
            onPressed: () {
              context.read<TaskProvider>().deleteTask(widget.taskToEdit!.id);
              Navigator.pop(context);
              Navigator.pop(context);
            },
            child: const Text('刪除', style: TextStyle(color: Color(0xFFFF453A))),
          ),
        ],
      ),
    );
  }

  void _saveTask() {
    final title = _titleController.text.trim();
    DateTime? dueDate;
    if (_hasReminder && _selectedDate != null) {
      final time = _selectedTime ?? const TimeOfDay(hour: 0, minute: 0);
      dueDate = DateTime(_selectedDate!.year, _selectedDate!.month, _selectedDate!.day, time.hour, time.minute);
    }

    final provider = context.read<TaskProvider>();
    if (isEditing) {
      provider.updateTask(widget.taskToEdit!.copyWith(
        title: title,
        description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
        dueDate: dueDate,
        category: _selectedCategory,
        repeatRule: _selectedRepeat,
      ));
    } else {
      provider.addTask(
        title: title,
        description: _descController.text.trim().isEmpty ? null : _descController.text.trim(),
        dueDate: dueDate,
        category: _selectedCategory,
        repeatRule: _selectedRepeat,
      );
    }
    HapticFeedback.mediumImpact();
    Navigator.pop(context);
  }
}
