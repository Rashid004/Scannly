import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/task_repository.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/tasks/create_task_usecase.dart';
import '../../domain/usecases/tasks/delete_task_usecase.dart';
import '../../domain/usecases/tasks/get_tasks_usecase.dart';
import '../../domain/usecases/tasks/update_task_usecase.dart';
import 'scan_provider.dart';

// Filter state
enum TaskFilter { all, active, completed }

final taskFilterProvider = StateProvider<TaskFilter>((_) => TaskFilter.all);

// Use cases
final getTasksUseCaseProvider = Provider((ref) {
  return GetTasksUseCase(ref.read(taskRepositoryProvider));
});

final createTaskUseCaseProvider = Provider((ref) {
  return CreateTaskUseCase(ref.read(taskRepositoryProvider));
});

final updateTaskUseCaseProvider = Provider((ref) {
  return UpdateTaskUseCase(ref.read(taskRepositoryProvider));
});

final deleteTaskUseCaseProvider = Provider((ref) {
  return DeleteTaskUseCase(ref.read(taskRepositoryProvider));
});

// Notifier
class TasksNotifier extends AsyncNotifier<List<TaskEntity>> {
  @override
  Future<List<TaskEntity>> build() async {
    return ref.read(getTasksUseCaseProvider).call();
  }

  Future<void> refresh() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(getTasksUseCaseProvider).call(),
    );
  }

  Future<void> createTask(TaskEntity task) async {
    final created = await ref.read(createTaskUseCaseProvider).call(task);
    state = AsyncData([created, ...state.valueOrNull ?? []]);
  }

  Future<void> toggleComplete(TaskEntity task) async {
    final updated = await ref
        .read(updateTaskUseCaseProvider)
        .call(task.copyWith(isCompleted: !task.isCompleted));

    state = AsyncData(
      state.valueOrNull?.map((t) => t.id == updated.id ? updated : t).toList() ?? [],
    );
  }

  Future<void> updateTask(TaskEntity task) async {
    final updated = await ref.read(updateTaskUseCaseProvider).call(task);
    state = AsyncData(
      state.valueOrNull?.map((t) => t.id == updated.id ? updated : t).toList() ?? [],
    );
  }

  Future<void> deleteTask(String taskId) async {
    await ref.read(deleteTaskUseCaseProvider).call(taskId);
    state = AsyncData(
      state.valueOrNull?.where((t) => t.id != taskId).toList() ?? [],
    );
  }
}

final tasksProvider =
    AsyncNotifierProvider<TasksNotifier, List<TaskEntity>>(TasksNotifier.new);

/// Filtered tasks based on the current filter selection
final filteredTasksProvider = Provider<AsyncValue<List<TaskEntity>>>((ref) {
  final tasksAsync = ref.watch(tasksProvider);
  final filter = ref.watch(taskFilterProvider);

  return tasksAsync.whenData((tasks) {
    switch (filter) {
      case TaskFilter.active:
        return tasks.where((t) => !t.isCompleted).toList();
      case TaskFilter.completed:
        return tasks.where((t) => t.isCompleted).toList();
      case TaskFilter.all:
        return tasks;
    }
  });
});
