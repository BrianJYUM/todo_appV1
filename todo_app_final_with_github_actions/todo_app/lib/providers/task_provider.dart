import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';
import '../services/notification_service.dart';

class TaskProvider extends ChangeNotifier {
  final NotificationService _notificationService = NotificationService();
  List<Task> _tasks = [];
  TaskCategory? _selectedCategory;
  static const String _storageKey = 'tasks_data';
  final _uuid = const Uuid();

  List<Task> get tasks => _tasks;
  TaskCategory? get selectedCategory => _selectedCategory;

  List<Task> get filteredTasks {
    if (_selectedCategory == null) return _tasks;
    return _tasks
        .where((task) => task.category == _selectedCategory)
        .toList();
  }

  List<Task> get pendingTasks =>
      filteredTasks.where((t) => !t.isCompleted).toList();

  List<Task> get completedTasks =>
      filteredTasks.where((t) => t.isCompleted).toList();

  int get totalTodayTasks {
    final today = DateTime.now();
    return _tasks.where((t) {
      if (t.dueDate == null) return false;
      final d = t.dueDate!;
      return d.year == today.year &&
          d.month == today.month &&
          d.day == today.day;
    }).length;
  }

  int get completedTodayTasks {
    final today = DateTime.now();
    return _tasks.where((t) {
      if (!t.isCompleted || t.dueDate == null) return false;
      final d = t.dueDate!;
      return d.year == today.year &&
          d.month == today.month &&
          d.day == today.day;
    }).length;
  }

  double get todayProgress {
    final total = totalTodayTasks;
    if (total == 0) return 0.0;
    return completedTodayTasks / total;
  }

  TaskProvider() {
    _loadTasks();
  }

  void setSelectedCategory(TaskCategory? category) {
    _selectedCategory = category;
    notifyListeners();
  }

  void addTask({
    required String title,
    String? description,
    DateTime? dueDate,
    TaskCategory category = TaskCategory.personal,
    RepeatRule repeatRule = RepeatRule.none,
  }) {
    final task = Task(
      id: _uuid.v4(),
      title: title,
      description: description,
      createdAt: DateTime.now(),
      dueDate: dueDate,
      category: category,
      repeatRule: repeatRule,
    );
    _tasks.insert(0, task);
    _saveTasks();
    if (dueDate != null) {
      _notificationService.scheduleTaskNotification(task);
    }
    notifyListeners();
  }

  void toggleTask(String id) {
    final index = _tasks.indexWhere((t) => t.id == id);
    if (index != -1) {
      final updatedTask = _tasks[index].copyWith(
        isCompleted: !_tasks[index].isCompleted,
      );
      _tasks[index] = updatedTask;
      
      if (updatedTask.isCompleted) {
        _notificationService.cancelNotification(updatedTask.id);
      } else if (updatedTask.dueDate != null) {
        _notificationService.scheduleTaskNotification(updatedTask);
      }
      
      _saveTasks();
      notifyListeners();
    }
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    _notificationService.cancelNotification(id);
    _saveTasks();
    notifyListeners();
  }

  void updateTask(Task updated) {
    final index = _tasks.indexWhere((t) => t.id == updated.id);
    if (index != -1) {
      _tasks[index] = updated;
      
      // 更新通知排程
      _notificationService.cancelNotification(updated.id);
      if (!updated.isCompleted && updated.dueDate != null) {
        _notificationService.scheduleTaskNotification(updated);
      }
      
      _saveTasks();
      notifyListeners();
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = _tasks.map((t) => t.toJson()).toList();
    await prefs.setString(_storageKey, jsonEncode(jsonList));
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_storageKey);
    if (raw != null) {
      final List<dynamic> jsonList = jsonDecode(raw) as List<dynamic>;
      _tasks = jsonList
          .map((e) => Task.fromJson(e as Map<String, dynamic>))
          .toList();
      notifyListeners();
    } else {
      _loadSampleTasks();
    }
  }

  void _loadSampleTasks() {
    final now = DateTime.now();
    _tasks = [
      Task(
        id: _uuid.v4(),
        title: '完成季度報告',
        description: '整理 Q1 銷售數據並製作簡報',
        createdAt: now,
        dueDate: now,
        category: TaskCategory.work,
        repeatRule: RepeatRule.none,
      ),
      Task(
        id: _uuid.v4(),
        title: '買牛奶和雞蛋',
        createdAt: now,
        dueDate: now,
        category: TaskCategory.shopping,
        repeatRule: RepeatRule.none,
      ),
      Task(
        id: _uuid.v4(),
        title: '早上跑步 30 分鐘',
        createdAt: now,
        dueDate: now,
        category: TaskCategory.health,
        repeatRule: RepeatRule.daily,
        isCompleted: true,
      ),
      Task(
        id: _uuid.v4(),
        title: '回覆客戶 Email',
        createdAt: now,
        dueDate: now,
        category: TaskCategory.work,
        repeatRule: RepeatRule.none,
        isCompleted: true,
      ),
      Task(
        id: _uuid.v4(),
        title: '預約牙醫',
        createdAt: now,
        dueDate: now.add(const Duration(days: 3)),
        category: TaskCategory.health,
        repeatRule: RepeatRule.none,
      ),
    ];
    _saveTasks();
    notifyListeners();
  }
}
