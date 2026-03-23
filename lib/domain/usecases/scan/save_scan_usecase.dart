import '../../../data/models/scan_model.dart';
import '../../../data/repositories/scan_repository.dart';
import '../../../data/repositories/task_repository.dart';
import '../../entities/scan_entity.dart';
import '../../entities/task_entity.dart';

class SaveScanUseCase {
  final ScanRepository _scanRepository;
  final TaskRepository _taskRepository;

  SaveScanUseCase(this._scanRepository, this._taskRepository);

  /// Saves the scan to the DB then bulk-inserts extracted tasks linked to it.
  Future<ScanModel> call(ScanEntity scan) async {
    final savedScan = await _scanRepository.saveScan(scan);

    if (scan.tasks.isNotEmpty && savedScan.id != null) {
      final tasksWithScanId = scan.tasks.map((t) {
        return TaskEntity(
          userId: t.userId,
          scanId: savedScan.id,
          title: t.title,
          createdAt: t.createdAt,
        );
      }).toList();

      await _taskRepository.bulkCreateTasks(tasksWithScanId);
    }

    return savedScan;
  }
}
