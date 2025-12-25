import 'package:flutter/material.dart';
import '../models/task.dart';
import '../services/database_helper.dart';
import '../utils/app_theme.dart';
import '../widgets/task_card.dart';
import '../widgets/common_widgets.dart';
import 'task_editor_screen.dart';

/// Halaman utama dengan tema cyberpunk
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  final TextEditingController _searchController = TextEditingController();

  List<Task> _tasks = [];
  List<Task> _filteredTasks = [];
  Map<String, int> _stats = {};
  bool _isLoading = true;
  bool _isSearching = false;
  String _filterStatus = 'All'; // All, Pending, Completed

  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _fadeAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );
    _loadData();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final tasks = await _dbHelper.getAllTasks();
      final stats = await _dbHelper.getStats();

      setState(() {
        _tasks = tasks;
        _filteredTasks = tasks;
        _stats = stats;
        _isLoading = false;
      });
      
      _animationController.forward(from: 0);
      _applyFilter();
    } catch (e) {
      setState(() => _isLoading = false);
      _showSnackBar('Failed to load data', isError: true);
    }
  }

  void _applyFilter() {
    final query = _searchController.text.toLowerCase();

    setState(() {
      _filteredTasks = _tasks.where((task) {
        // Apply status filter
        bool matchesStatus = true;
        if (_filterStatus == 'Pending') {
          matchesStatus = !task.isCompleted;
        } else if (_filterStatus == 'Completed') {
          matchesStatus = task.isCompleted;
        }

        // Apply search filter
        final matchesSearch = query.isEmpty ||
            task.title.toLowerCase().contains(query) ||
            task.description.toLowerCase().contains(query);

        return matchesStatus && matchesSearch;
      }).toList();
    });
  }

  Future<void> _openTaskEditor({Task? task}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => TaskEditorScreen(task: task),
      ),
    );

    if (result == true) {
      _loadData();
    }
  }

  Future<void> _toggleTaskCompletion(Task task) async {
    await _dbHelper.toggleTaskCompletion(task.id);
    _loadData();

    _showSnackBar(
      task.isCompleted ? 'Task reopened' : 'Task completed! 🎉',
      color: task.isCompleted ? AppColors.neonCyan : AppColors.neonGreen,
    );
  }

  Future<void> _deleteTask(Task task) async {
    await _dbHelper.deleteTask(task.id);
    _loadData();
    _showSnackBar('Task deleted', color: AppColors.neonRed);
  }

  void _showSnackBar(String message, {Color? color, bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            if (color != null)
              Container(
                width: 4,
                height: 24,
                margin: const EdgeInsets.only(right: 12),
                decoration: BoxDecoration(
                  color: color,
                  borderRadius: BorderRadius.circular(2),
                  boxShadow: [
                    BoxShadow(color: color.withOpacity(0.5), blurRadius: 8),
                  ],
                ),
              ),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? AppColors.neonRed.withOpacity(0.2) : AppColors.surfaceLight,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(
            color: (color ?? AppColors.neonCyan).withOpacity(0.3),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeader(),

            // Stats
            _buildStats(),

            // Search & Filter
            _buildSearchAndFilter(),

            // Task List
            Expanded(
              child: _isLoading
                  ? _buildLoadingState()
                  : _buildTaskList(),
            ),
          ],
        ),
      ),
      floatingActionButton: _buildFAB(),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Glowing title
                ShaderMask(
                  shaderCallback: (bounds) => AppColors.neonGradient.createShader(bounds),
                  child: const Text(
                    'TASK MANAGER',
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                      letterSpacing: 3,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${_stats['pending'] ?? 0} tasks pending',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
          // Menu button with glow
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.neonPurple.withOpacity(0.3),
                  blurRadius: 12,
                ),
              ],
            ),
            child: IconButton(
              onPressed: () => _showOptionsMenu(),
              icon: const Icon(Icons.more_vert_rounded),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.surface,
                foregroundColor: AppColors.neonPurple,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStats() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
        child: Row(
          children: [
            Expanded(
              child: StatsCard(
                label: 'PENDING',
                value: _stats['pending'] ?? 0,
                color: AppColors.neonCyan,
                icon: Icons.pending_actions_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatsCard(
                label: 'COMPLETED',
                value: _stats['completed'] ?? 0,
                color: AppColors.neonGreen,
                icon: Icons.check_circle_rounded,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatsCard(
                label: 'OVERDUE',
                value: _stats['overdue'] ?? 0,
                color: AppColors.neonRed,
                icon: Icons.warning_rounded,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchAndFilter() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Column(
        children: [
          // Search bar
          TextField(
            controller: _searchController,
            onChanged: (value) {
              setState(() => _isSearching = value.isNotEmpty);
              _applyFilter();
            },
            style: const TextStyle(color: AppColors.textPrimary),
            decoration: InputDecoration(
              hintText: 'Search tasks...',
              prefixIcon: Icon(
                Icons.search_rounded,
                color: _isSearching ? AppColors.neonCyan : AppColors.textMuted,
              ),
              suffixIcon: _isSearching
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _isSearching = false);
                        _applyFilter();
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 12),

          // Filter chips
          Row(
            children: [
              _buildFilterChip('All', Icons.list_rounded),
              const SizedBox(width: 8),
              _buildFilterChip('Pending', Icons.pending_rounded),
              const SizedBox(width: 8),
              _buildFilterChip('Completed', Icons.check_circle_outline_rounded),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, IconData icon) {
    final isSelected = _filterStatus == label;
    final color = label == 'Pending'
        ? AppColors.neonCyan
        : label == 'Completed'
            ? AppColors.neonGreen
            : AppColors.neonPurple;

    return GestureDetector(
      onTap: () {
        setState(() => _filterStatus = label);
        _applyFilter();
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withOpacity(0.2) : AppColors.surfaceLight,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : AppColors.surfaceBorder,
            width: isSelected ? 1.5 : 1,
          ),
          boxShadow: isSelected
              ? [BoxShadow(color: color.withOpacity(0.3), blurRadius: 8)]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected ? color : AppColors.textMuted,
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                color: isSelected ? color : AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
            width: 48,
            height: 48,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              valueColor: AlwaysStoppedAnimation<Color>(
                AppColors.neonCyan.withOpacity(0.8),
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Loading...',
            style: TextStyle(
              color: AppColors.textSecondary,
              letterSpacing: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskList() {
    if (_filteredTasks.isEmpty) {
      if (_isSearching) {
        return SearchEmptyState(searchQuery: _searchController.text);
      }
      return EmptyState(
        buttonText: 'Create Task',
        onButtonPressed: () => _openTaskEditor(),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppColors.neonCyan,
      backgroundColor: AppColors.surface,
      child: ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
        itemCount: _filteredTasks.length,
        itemBuilder: (context, index) {
          final task = _filteredTasks[index];
          return FadeTransition(
            opacity: _fadeAnimation,
            child: TaskCard(
              task: task,
              onTap: () => _openTaskEditor(task: task),
              onDelete: () => _deleteTask(task),
              onToggleComplete: () => _toggleTaskCompletion(task),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFAB() {
    return Container(
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: AppColors.neonCyan.withOpacity(0.4),
            blurRadius: 16,
            spreadRadius: 2,
          ),
        ],
      ),
      child: FloatingActionButton(
        onPressed: () => _openTaskEditor(),
        child: const Icon(Icons.add_rounded, size: 28),
      ),
    );
  }

  void _showOptionsMenu() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Handle bar
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surfaceBorder,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),

            // Options
            _buildOptionTile(
              icon: Icons.delete_sweep_rounded,
              label: 'Clear Completed Tasks',
              color: AppColors.neonRed,
              onTap: () async {
                Navigator.pop(context);
                final count = await _dbHelper.deleteCompletedTasks();
                _loadData();
                _showSnackBar('$count completed tasks deleted', color: AppColors.neonRed);
              },
            ),
            _buildOptionTile(
              icon: Icons.refresh_rounded,
              label: 'Refresh',
              color: AppColors.neonCyan,
              onTap: () {
                Navigator.pop(context);
                _loadData();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionTile({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Icon(icon, color: color, size: 20),
      ),
      title: Text(
        label,
        style: const TextStyle(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
    );
  }
}
