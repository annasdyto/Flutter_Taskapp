import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../models/task.dart';

/// Service untuk mengelola database Hive
class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Box? _tasksBox;
  static const String _boxName = 'tasks';
  static const _uuid = Uuid();

  DatabaseHelper._internal();

  factory DatabaseHelper() => _instance;

  /// Inisialisasi database
  static Future<void> initialize() async {
    await Hive.initFlutter();
    _tasksBox = await Hive.openBox(_boxName);

    // Insert sample data jika kosong
    if (_tasksBox!.isEmpty) {
      await _insertSampleData();
    }
  }

  Box get _box {
    if (_tasksBox == null) {
      throw Exception('Database belum diinisialisasi');
    }
    return _tasksBox!;
  }

  /// Sample data
  static Future<void> _insertSampleData() async {
    final sampleTasks = [
      {
        'id': _uuid.v4(),
        'title': 'Complete Flutter Project',
        'description': 'Finish the CRUD app with cyberpunk theme',
        'priority': 'High',
        'createdAt': DateTime.now().toIso8601String(),
        'dueDate': DateTime.now().add(const Duration(days: 2)).toIso8601String(),
        'isCompleted': false,
      },
      {
        'id': _uuid.v4(),
        'title': 'Review Code Architecture',
        'description': 'Check for best practices and optimization',
        'priority': 'Medium',
        'createdAt': DateTime.now().subtract(const Duration(days: 1)).toIso8601String(),
        'dueDate': DateTime.now().add(const Duration(days: 5)).toIso8601String(),
        'isCompleted': false,
      },
      {
        'id': _uuid.v4(),
        'title': 'Setup Development Environment',
        'description': 'Install all required dependencies',
        'priority': 'Low',
        'createdAt': DateTime.now().subtract(const Duration(days: 3)).toIso8601String(),
        'dueDate': null,
        'isCompleted': true,
      },
      {
        'id': _uuid.v4(),
        'title': 'Fix Critical Bug',
        'description': 'Database connection issue on startup',
        'priority': 'Urgent',
        'createdAt': DateTime.now().toIso8601String(),
        'dueDate': DateTime.now().toIso8601String(),
        'isCompleted': false,
      },
    ];

    for (final task in sampleTasks) {
      await _tasksBox!.put(task['id'], task);
    }
  }

  // ============ CRUD Operations ============

  /// CREATE - Tambah task baru
  Future<String> insertTask(Task task) async {
    final id = _uuid.v4();
    final newTask = Task(
      id: id,
      title: task.title,
      description: task.description,
      priority: task.priority,
      createdAt: task.createdAt,
      dueDate: task.dueDate,
      isCompleted: task.isCompleted,
    );
    await _box.put(id, newTask.toMap());
    return id;
  }

  /// READ - Ambil semua tasks
  Future<List<Task>> getAllTasks() async {
    final List<Task> tasks = [];

    for (var key in _box.keys) {
      final data = _box.get(key);
      if (data != null) {
        tasks.add(Task.fromMap(data));
      }
    }

    // Sort: incomplete first, then by priority, then by due date
    tasks.sort((a, b) {
      // Completed tasks go to bottom
      if (a.isCompleted != b.isCompleted) {
        return a.isCompleted ? 1 : -1;
      }

      // Sort by priority
      final priorityOrder = {'Urgent': 0, 'High': 1, 'Medium': 2, 'Low': 3};
      final aPriority = priorityOrder[a.priority] ?? 2;
      final bPriority = priorityOrder[b.priority] ?? 2;
      
      if (aPriority != bPriority) {
        return aPriority.compareTo(bPriority);
      }

      // Sort by due date
      if (a.dueDate != null && b.dueDate != null) {
        return a.dueDate!.compareTo(b.dueDate!);
      }
      if (a.dueDate != null) return -1;
      if (b.dueDate != null) return 1;

      return b.createdAt.compareTo(a.createdAt);
    });

    return tasks;
  }

  /// READ - Ambil task by ID
  Future<Task?> getTaskById(String id) async {
    final data = _box.get(id);
    if (data == null) return null;
    return Task.fromMap(data);
  }

  /// READ - Ambil tasks berdasarkan status
  Future<List<Task>> getTasksByStatus(bool isCompleted) async {
    final allTasks = await getAllTasks();
    return allTasks.where((task) => task.isCompleted == isCompleted).toList();
  }

  /// READ - Search tasks
  Future<List<Task>> searchTasks(String keyword) async {
    final allTasks = await getAllTasks();
    final lowerKeyword = keyword.toLowerCase();

    return allTasks.where((task) =>
        task.title.toLowerCase().contains(lowerKeyword) ||
        task.description.toLowerCase().contains(lowerKeyword)).toList();
  }

  /// UPDATE - Update task
  Future<void> updateTask(Task task) async {
    await _box.put(task.id, task.toMap());
  }

  /// UPDATE - Toggle completion
  Future<void> toggleTaskCompletion(String id) async {
    final task = await getTaskById(id);
    if (task != null) {
      final updatedTask = task.copyWith(isCompleted: !task.isCompleted);
      await _box.put(id, updatedTask.toMap());
    }
  }

  /// DELETE - Hapus task
  Future<void> deleteTask(String id) async {
    await _box.delete(id);
  }

  /// DELETE - Hapus semua completed tasks
  Future<int> deleteCompletedTasks() async {
    final completedTasks = await getTasksByStatus(true);
    for (final task in completedTasks) {
      await _box.delete(task.id);
    }
    return completedTasks.length;
  }

  /// Stats
  Future<Map<String, int>> getStats() async {
    final allTasks = await getAllTasks();
    final completed = allTasks.where((t) => t.isCompleted).length;
    final pending = allTasks.where((t) => !t.isCompleted).length;
    final overdue = allTasks.where((t) => t.isOverdue).length;

    return {
      'total': allTasks.length,
      'completed': completed,
      'pending': pending,
      'overdue': overdue,
    };
  }
}
