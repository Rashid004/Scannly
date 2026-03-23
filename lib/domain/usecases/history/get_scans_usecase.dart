import '../../../data/models/scan_model.dart';
import '../../../data/repositories/scan_repository.dart';

class GetScansUseCase {
  final ScanRepository _repository;

  GetScansUseCase(this._repository);

  Future<List<ScanModel>> call({int page = 0}) =>
      _repository.getScans(page: page);
}
