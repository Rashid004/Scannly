import '../../../data/repositories/scan_repository.dart';

class DeleteScanUseCase {
  final ScanRepository _repository;

  DeleteScanUseCase(this._repository);

  Future<void> call(String scanId, {String? imageUrl}) =>
      _repository.deleteScan(scanId, imageUrl: imageUrl);
}
