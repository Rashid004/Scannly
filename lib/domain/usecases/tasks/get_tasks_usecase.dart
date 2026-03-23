import '../../../data/models/task_model.dart';
import '../../../data/repositories/task_repository.dart';

class GetTasksUseCase {
  final TaskRepository _repository;

  GetTasksUseCase(this._repository);

  Future<List<TaskModel>> call({bool? completedFilter}) =>
      _repository.getTasks(completedFilter: completedFilter);
}
