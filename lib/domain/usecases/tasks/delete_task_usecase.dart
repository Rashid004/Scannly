import '../../../data/repositories/task_repository.dart';
import '../../../data/services/notification_service.dart';

class DeleteTaskUseCase {
  final TaskRepository _repository;

  DeleteTaskUseCase(this._repository);

  Future<void> call(String taskId) async {
    await _repository.deleteTask(taskId);
    await NotificationService.cancelTaskReminder(taskId);
  }
}
