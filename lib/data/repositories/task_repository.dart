import '../../core/exceptions/network_exception.dart';
import '../../core/utils/logger.dart';
import '../../domain/entities/task_entity.dart';
import '../models/task_model.dart';
import '../services/supabase_service.dart';

class TaskRepository {
  final _client = SupabaseService.client;

  Future<List<TaskModel>> getTasks({bool? completedFilter}) async {
    try {
      var query = _client.from('tasks').select().order('created_at', ascending: false);

      if (completedFilter != null) {
        query = query.eq('is_completed', completedFilter);
      }

      final data = await query;
      return (data as List<dynamic>)
          .map((row) => TaskModel.fromJson(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      appLogger.e('Get tasks failed', error: e);
      throw NetworkException('Failed to load tasks.');
    }
  }

  Future<List<TaskModel>> getTasksByScan(String scanId) async {
    try {
      final data = await _client
          .from('tasks')
          .select()
          .eq('scan_id', scanId)
          .order('created_at');

      return (data as List<dynamic>)
          .map((row) => TaskModel.fromJson(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw NetworkException('Failed to load tasks for this scan.');
    }
  }

  Future<TaskModel> createTask(TaskEntity task) async {
    try {
      final data = await _client
          .from('tasks')
          .insert(TaskModel.fromEntity(task).toJson())
          .select()
          .single();

      return TaskModel.fromJson(data);
    } catch (e) {
      appLogger.e('Create task failed', error: e);
      throw NetworkException('Failed to create task.');
    }
  }

  Future<TaskModel> updateTask(TaskEntity task) async {
    if (task.id == null) throw NetworkException('Task ID is required for updates.');

    try {
      final data = await _client
          .from('tasks')
          .update(TaskModel.fromEntity(task).toJson())
          .eq('id', task.id!)
          .select()
          .single();

      return TaskModel.fromJson(data);
    } catch (e) {
      appLogger.e('Update task failed', error: e);
      throw NetworkException('Failed to update task.');
    }
  }

  Future<void> deleteTask(String taskId) async {
    try {
      await _client.from('tasks').delete().eq('id', taskId);
    } catch (e) {
      appLogger.e('Delete task failed', error: e);
      throw NetworkException('Failed to delete task.');
    }
  }

  /// Bulk insert tasks extracted from a scan
  Future<List<TaskModel>> bulkCreateTasks(List<TaskEntity> tasks) async {
    if (tasks.isEmpty) return [];

    try {
      final data = await _client
          .from('tasks')
          .insert(tasks.map((t) => TaskModel.fromEntity(t).toJson()).toList())
          .select();

      return (data as List<dynamic>)
          .map((row) => TaskModel.fromJson(row as Map<String, dynamic>))
          .toList();
    } catch (e) {
      appLogger.e('Bulk create tasks failed', error: e);
      throw NetworkException('Failed to save extracted tasks.');
    }
  }
}
