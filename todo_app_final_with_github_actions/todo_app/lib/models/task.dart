import 'dart:convert';

enum TaskCategory {
  personal,
  work,
  shopping,
  health,
  other,
}

enum RepeatRule {
  none,
  daily,
  weekly,
  monthly,
}

extension TaskCategoryExtension on TaskCategory {
  String get displayName {
    switch (this) {
      case TaskCategory.personal:
        return '個人';
      case TaskCategory.work:
        return '工作';
      case TaskCategory.shopping:
        return '購物';
      case TaskCategory.health:
        return '健康';
      case TaskCategory.other:
        return '其他';
    }
  }

  String get emoji {
    switch (this) {
      case TaskCategory.personal:
        return '🏠';
      case TaskCategory.work:
        return '💼';
      case TaskCategory.shopping:
        return '🛒';
      case TaskCategory.health:
        return '❤️';
      case TaskCategory.other:
        return '📌';
    }
  }
}

extension RepeatRuleExtension on RepeatRule {
  String get displayName {
    switch (this) {
      case RepeatRule.none:
        return '不重複';
      case RepeatRule.daily:
        return '每天';
      case RepeatRule.weekly:
        return '每週';
      case RepeatRule.monthly:
        return '每月';
    }
  }
}

class Task {
  final String id;
  String title;
  String? description;
  bool isCompleted;
  DateTime createdAt;
  DateTime? dueDate;
  TaskCategory category;
  RepeatRule repeatRule;

  Task({
    required this.id,
    required this.title,
    this.description,
    this.isCompleted = false,
    required this.createdAt,
    this.dueDate,
    this.category = TaskCategory.personal,
    this.repeatRule = RepeatRule.none,
  });

  Task copyWith({
    String? id,
    String? title,
    String? description,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? dueDate,
    TaskCategory? category,
    RepeatRule? repeatRule,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      dueDate: dueDate ?? this.dueDate,
      category: category ?? this.category,
      repeatRule: repeatRule ?? this.repeatRule,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'category': category.index,
      'repeatRule': repeatRule.index,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String?,
      isCompleted: json['isCompleted'] as bool,
      createdAt: DateTime.parse(json['createdAt'] as String),
      dueDate: json['dueDate'] != null
          ? DateTime.parse(json['dueDate'] as String)
          : null,
      category: TaskCategory.values[json['category'] as int],
      repeatRule: RepeatRule.values[json['repeatRule'] as int],
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory Task.fromJsonString(String jsonString) =>
      Task.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
}
