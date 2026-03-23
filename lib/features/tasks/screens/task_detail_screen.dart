import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../domain/entities/task_entity.dart';
import '../../../presentation/providers/tasks_provider.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_snackbar.dart';
import '../../../shared/widgets/loading_widget.dart';

class TaskDetailScreen extends ConsumerStatefulWidget {
  final String taskId;

  const TaskDetailScreen({super.key, required this.taskId});

  @override
  ConsumerState<TaskDetailScreen> createState() => _TaskDetailScreenState();
}

class _TaskDetailScreenState extends ConsumerState<TaskDetailScreen> {
  late TextEditingController _titleController;
  DateTime? _selectedDueDate;
  bool _isEditing = false;

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController();
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tasksAsync = ref.watch(tasksProvider);

    return tasksAsync.when(
      loading: () => const FullScreenLoader(),
      error: (e, _) => Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(e.toString())),
      ),
      data: (tasks) {
        final task = tasks.where((t) => t.id == widget.taskId).firstOrNull;
        if (task == null) {
          return Scaffold(
            appBar: AppBar(),
            body: const Center(child: Text('Task not found')),
          );
        }

        if (!_isEditing) _titleController.text = task.title;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Task'),
            actions: [
              IconButton(
                icon: Icon(_isEditing ? Icons.close : Icons.edit_outlined),
                onPressed: () => setState(() => _isEditing = !_isEditing),
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Status chip
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: task.isCompleted
                        ? AppColors.success.withOpacity(0.1)
                        : AppColors.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(100),
                  ),
                  child: Text(
                    task.isCompleted ? 'Completed' : 'Active',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: task.isCompleted
                              ? AppColors.success
                              : AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                const SizedBox(height: 20),

                // Title
                _isEditing
                    ? TextField(
                        controller: _titleController,
                        style: Theme.of(context).textTheme.headlineMedium,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          hintText: 'Task title...',
                        ),
                      )
                    : Text(
                        task.title,
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                const SizedBox(height: 24),

                // Due date
                Row(
                  children: [
                    Icon(Icons.calendar_today_outlined,
                        size: 18, color: AppColors.subtleLight),
                    const SizedBox(width: 8),
                    Text(
                      task.dueDate != null
                          ? DateFormatter.fullDate(task.dueDate!)
                          : 'No due date',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (_isEditing) ...[
                      const SizedBox(width: 12),
                      TextButton(
                        onPressed: () => _pickDueDate(context, task),
                        child: const Text('Change'),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),

                // Created at
                Row(
                  children: [
                    Icon(Icons.access_time, size: 18, color: AppColors.subtleLight),
                    const SizedBox(width: 8),
                    Text(
                      'Created ${DateFormatter.timeAgo(task.createdAt)}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.subtleLight,
                          ),
                    ),
                  ],
                ),
                const Spacer(),

                if (_isEditing)
                  AppButton(
                    label: 'Save Changes',
                    onPressed: () => _saveTask(task),
                  )
                else
                  AppButton(
                    label: task.isCompleted ? 'Mark as Active' : 'Mark as Complete',
                    onPressed: () => _toggleComplete(task),
                    variant: task.isCompleted
                        ? AppButtonVariant.secondary
                        : AppButtonVariant.primary,
                  ),
                const SizedBox(height: 12),
                AppButton(
                  label: 'Delete Task',
                  onPressed: () => _deleteTask(context, task),
                  variant: AppButtonVariant.danger,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickDueDate(BuildContext context, TaskEntity task) async {
    final date = await showDatePicker(
      context: context,
      initialDate: task.dueDate ?? DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => _selectedDueDate = date);
  }

  Future<void> _saveTask(TaskEntity task) async {
    await ref.read(tasksProvider.notifier).updateTask(
          task.copyWith(
            title: _titleController.text.trim(),
            dueDate: _selectedDueDate ?? task.dueDate,
          ),
        );
    if (mounted) {
      setState(() => _isEditing = false);
      AppSnackbar.success(context, 'Task updated');
    }
  }

  Future<void> _toggleComplete(TaskEntity task) async {
    await ref.read(tasksProvider.notifier).toggleComplete(task);
    if (mounted) AppSnackbar.success(context, 'Task updated');
  }

  Future<void> _deleteTask(BuildContext context, TaskEntity task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Task'),
        content: const Text('Are you sure you want to delete this task?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && task.id != null && mounted) {
      await ref.read(tasksProvider.notifier).deleteTask(task.id!);
      if (mounted) context.pop();
    }
  }
}
