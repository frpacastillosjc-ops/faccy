import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/maintenance_task.dart';
import '../data/database_helper.dart';
import 'maintenance_form_page.dart';

class MaintenancePage extends StatefulWidget {
  const MaintenancePage({super.key});

  @override
  State<MaintenancePage> createState() => _MaintenancePageState();
}

class _MaintenancePageState extends State<MaintenancePage> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<MaintenanceTask> _tasks = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Future<void> _loadTasks() async {
    setState(() => _isLoading = true);
    final data = await _dbHelper.getMaintenanceTasks();
    setState(() {
      _tasks = data.map((map) => MaintenanceTask.fromMap(map)).toList();
      _isLoading = false;
    });
  }

  void _navigateToAddEdit([MaintenanceTask? task]) async {
    final result = await Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => MaintenanceFormPage(task: task)),
    );
    if (result == true) {
      _loadTasks();
    }
  }

  void _deleteTask(MaintenanceTask task) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirm Delete'),
        content: Text('Delete maintenance task "${task.title}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.danger),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true && task.id != null) {
      await _dbHelper.deleteMaintenanceTask(task.id!);
      _loadTasks();
    }
  }

  void _markAsComplete(MaintenanceTask task) async {
    if (task.id == null) return;
    await _dbHelper.updateMaintenanceTask(task.id!, {'status': 'completed'});
    _loadTasks();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.surface,
      appBar: AppBar(
        title: const Text('Maintenance Tasks'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadTasks),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _tasks.isEmpty
          ? const Center(child: Text('No maintenance tasks found.'))
          : ListView.separated(
              padding: const EdgeInsets.all(16.0),
              itemCount: _tasks.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final task = _tasks[index];

                Color statusColor = AppTheme.warning;
                if (task.status == 'in_progress') statusColor = AppTheme.info;
                if (task.status == 'completed') statusColor = AppTheme.success;

                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: statusColor.withOpacity(0.1),
                      child: Icon(Icons.build, color: statusColor),
                    ),
                    title: Text(
                      task.title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(
                          task.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(
                              AppTheme.radiusSm,
                            ),
                            border: Border.all(
                              color: statusColor.withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            task.status.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              color: statusColor,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    isThreeLine: true,
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) {
                        if (value == 'edit') {
                          _navigateToAddEdit(task);
                        } else if (value == 'complete') {
                          _markAsComplete(task);
                        } else if (value == 'delete') {
                          _deleteTask(task);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(value: 'edit', child: Text('Edit')),
                        if (task.status != 'completed')
                          const PopupMenuItem(
                            value: 'complete',
                            child: Text('Mark as Complete'),
                          ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Text(
                            'Delete',
                            style: TextStyle(color: AppTheme.danger),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _navigateToAddEdit(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
