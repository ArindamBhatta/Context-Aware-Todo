import 'package:flutter/material.dart';

import 'package:uuid/uuid.dart';

const Uuid uuid = Uuid();

//Urgency Levels
enum TodoUrgencyLevel {
  urgentImportant("Urgent Important", "urgent_important"),
  notUrgentImportant("Not Urgent Important", "not_urgent_important"),
  notImportantUrgent("Not Important Urgent", "urgent_not_important"),
  notImportantNotUrgent("Not Important Not Urgent", "not_urgent_not_important");

  /// Display / local SQLite value.
  final String value;

  /// Value sent to the Laravel API (matches `App\Enums\UrgencyLevel`).
  final String apiValue;
  const TodoUrgencyLevel(this.value, this.apiValue);

  /// Converts a stored display value to the API value, or null if unknown.
  static String? toApiValue(String value) {
    for (final level in TodoUrgencyLevel.values) {
      if (level.value == value) return level.apiValue;
    }
    return null;
  }
}

//Urgency Level Icons
IconData getTodoIconData(String urgencyLevel) {
  switch (urgencyLevel) {
    case 'Urgent Important':
      return Icons.priority_high;
    case 'Not Urgent Important':
      return Icons.check_circle_outline;
    case 'Not Important Urgent':
      return Icons.access_alarm;
    case 'Not Important Not Urgent':
      return Icons.check_circle;
    default:
      return Icons.error;
  }
}

// Different Categories of Todos
enum Category {
  office("Office"),
  health("Health"),
  finance("Finance"),
  home("Home"),
  personal("Personal"),
  career("Career"),
  self("Self"),
  leisure("Leisure"),
  fun("Fun");

  /// Display / local SQLite value.
  final String value;
  const Category(this.value);

  /// Value sent to the Laravel API (matches `App\Enums\Category`).
  String get apiValue => name;

  /// Converts a stored display value to the API value, or null if unknown.
  static String? toApiValue(String value) {
    for (final category in Category.values) {
      if (category.value == value) return category.apiValue;
    }
    return null;
  }
}

/// Task types. Local values are 'quick' / 'project'; the API uses
/// `quick_task` / `project_task` (matches `App\Enums\TaskType`).
const Map<String, String> taskTypeApiValues = {
  'quick': 'quick_task',
  'project': 'project_task',
};

final Map<String, String> categoryImageMap = {
  'Office': 'assets/images/categories/Office.jpg',
  'Health': 'assets/images/categories/Health.jpg',
  'Finance': 'assets/images/categories/finance.jpg',
  'Home': 'assets/images/categories/Home.jpg',
  'Personal': 'assets/images/categories/Personal.jpg',
  'Career': 'assets/images/categories/Career.jpg',
  'Self': 'assets/images/categories/Self_Development.jpg',
  'Leisure': 'assets/images/categories/Leisure.jpg',
  'Fun': 'assets/images/categories/Fun.jpg',
};

class TodoModel {
  final String id;
  final String category;
  final String name;
  final String description;
  final DateTime startTime;
  final DateTime endTime;
  final String urgencyLevel;
  final bool isPending;
  final String taskType; // 'quick' or 'project'

  TodoModel({
    String? id,
    required this.category,
    required this.name,
    required this.description,
    required this.startTime,
    required this.endTime,
    required this.urgencyLevel,
    required this.isPending,
    this.taskType = 'quick',
  }) : id = id ?? uuid.v4();

  TodoModel copyWith({
    String? id,
    String? category,
    String? name,
    String? description,
    DateTime? startTime,
    DateTime? endTime,
    String? urgencyLevel,
    bool? isPending,
    String? taskType,
  }) {
    return TodoModel(
      id: id ?? this.id,
      category: category ?? this.category,
      name: name ?? this.name,
      description: description ?? this.description,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      urgencyLevel: urgencyLevel ?? this.urgencyLevel,
      isPending: isPending ?? this.isPending,
      taskType: taskType ?? this.taskType,
    );
  }

  /// JSON body for the Laravel API (snake_case enum values, real booleans).
  Map<String, Object?> toApiJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'category': Category.toApiValue(category) ?? category.toLowerCase(),
      'urgency_level':
          TodoUrgencyLevel.toApiValue(urgencyLevel) ?? urgencyLevel,
      'task_type': taskTypeApiValues[taskType] ?? taskType,
      'is_pending': isPending,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
    };
  }

  Map<String, Object?> toJson() {
    return {
      'id': id,
      'category': category,
      'name': name,
      'description': description,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'urgency_level': urgencyLevel,
      'is_pending': isPending ? 1 : 0,
      'task_type': taskType,
      'is_synced': 0, //! To be Synced
    };
  }

  //
  static String _readString(
    Map<String, Object?> json,
    List<String> keys, {
    String fallback = '',
  }) {
    for (final key in keys) {
      final value = json[key];
      if (value == null) continue;

      final text = value.toString();
      if (text.isNotEmpty) {
        return text;
      }
    }

    return fallback;
  }

  static DateTime _readDateTime(
    Map<String, Object?> json,
    List<String> keys, {
    required DateTime fallback,
  }) {
    for (final key in keys) {
      final value = json[key];
      if (value is String && value.isNotEmpty) {
        return DateTime.parse(value);
      }
    }

    return fallback;
  }

  //SQLite stores booleans as 1/0(num).
  static bool _readBool(
    Map<String, Object?> json,
    List<String> keys, {
    bool fallback = false,
  }) {
    for (final key in keys) {
      final value = json[key];
      if (value == null) continue;

      if (value is bool) {
        return value;
      }

      if (value is num) {
        return value.toInt() == 1;
      }

      final text = value.toString().toLowerCase();
      if (text == '1' || text == 'true') {
        return true;
      }
      if (text == '0' || text == 'false') {
        return false;
      }
    }

    return fallback;
  }

  factory TodoModel.fromJson(Map<String, Object?> json) {
    final startTime = _readDateTime(json, [
      'start_time',
    ], fallback: DateTime.now());

    final endTime = _readDateTime(json, ['end_time'], fallback: startTime);

    return TodoModel(
      id: _readString(json, ['id'], fallback: uuid.v4()),

      category: _readString(json, [
        'category',
      ], fallback: Category.personal.value),

      name: _readString(json, ['name'], fallback: 'Untitled task'),

      description: _readString(json, ['description']),

      startTime: startTime,
      endTime: endTime,

      urgencyLevel: _readString(json, [
        'urgency_level',
      ], fallback: TodoUrgencyLevel.notUrgentImportant.value),
      isPending: _readBool(json, ['is_pending'], fallback: true),
      taskType: _readString(json, ['task_type'], fallback: 'quick'),
    );
  }
}
