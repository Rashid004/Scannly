import '../../../data/models/task_model.dart';
import '../../../data/repositories/task_repository.dart';
import '../../../data/services/notification_service.dart';
import '../../entities/task_entity.dart';

class CreateTaskUseCase {
  final TaskRepository _repository;

  CreateTaskUseCase(this._repository);

  Future<TaskModel> call(TaskEntity task) async {
    final saved = await _repository.createTask(task);

    // Schedule notification if due date is set
    if (saved.dueDate != null) {
      await NotificationService.scheduleTaskReminder(saved);
    }

    return saved;
  }
}
