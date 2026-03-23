import '../../../data/models/task_model.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../data/services/notification_service.dart';
import '../../entities/task_entity.dart';

class UpdateTaskUseCase {
  final TaskRepository _repository;

  UpdateTaskUseCase(this._repository);

  Future<TaskModel> call(TaskEntity task) async {
    final updated = await _repository.updateTask(task);

    // Re-schedule or cancel notification based on due date
    if (updated.id != null) {
      await NotificationService.cancelTaskReminder(updated.id!);
      if (updated.dueDate != null && !updated.isCompleted) {
        await NotificationService.scheduleTaskReminder(updated);
      }
    }

    return updated;
  }
}
