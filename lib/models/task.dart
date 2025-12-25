/// Model class untuk Task
class Task {
  final String id;
  final String title;
  final String description;
  final String priority; // Low, Medium, High, Urgent
  final DateTime createdAt;
  final DateTime? dueDate;
  final bool isCompleted;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.priority = 'Medium',
    DateTime? createdAt,
    this.dueDate,
    this.isCompleted = false,
  }) : createdAt = createdAt ?? DateTime.now();

  /// Convert Task ke Map
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'priority': priority,
      'createdAt': createdAt.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'isCompleted': isCompleted,
    };
  }

  /// Buat Task dari Map
  factory Task.fromMap(Map<dynamic, dynamic> map) {
    return Task(
      id: map['id'] as String,
      title: map['title'] as String,
      description: map['description'] as String? ?? '',
      priority: map['priority'] as String? ?? 'Medium',
      createdAt: DateTime.parse(map['createdAt'] as String),
      dueDate: map['dueDate'] != null 
          ? DateTime.parse(map['dueDate'] as String) 
          : null,
      isCompleted: map['isCompleted'] as bool? ?? false,
    );
  }

  /// Copy dengan perubahan
  Task copyWith({
    String? id,
    String? title,
    String? description,
    String? priority,
    DateTime? createdAt,
    DateTime? dueDate,
    bool? isCompleted,
    bool clearDueDate = false,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  /// Cek apakah task overdue
  bool get isOverdue {
    if (dueDate == null || isCompleted) return false;
    return DateTime.now().isAfter(dueDate!);
  }

  @override
  String toString() {
    return 'Task(id: $id, title: $title, priority: $priority, isCompleted: $isCompleted)';
  }
}
