import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repositories/scan_repository.dart';
import '../../domain/entities/scan_entity.dart';
import '../../domain/usecases/history/delete_scan_usecase.dart';
import '../../domain/usecases/history/get_scans_usecase.dart';
import 'scan_provider.dart';

final getScansUseCaseProvider = Provider((ref) {
  return GetScansUseCase(ref.read(scanRepositoryProvider));
});

final deleteScanUseCaseProvider = Provider((ref) {
  return DeleteScanUseCase(ref.read(scanRepositoryProvider));
});

class HistoryNotifier extends AsyncNotifier<List<ScanEntity>> {
  int _currentPage = 0;
  bool _hasMore = true;

  @override
  Future<List<ScanEntity>> build() async {
    _currentPage = 0;
    _hasMore = true;
    return ref.read(getScansUseCaseProvider).call(page: 0);
  }

  bool get hasMore => _hasMore;

  Future<void> loadMore() async {
    if (!_hasMore || state.isLoading) return;

    final current = state.valueOrNull ?? [];
    _currentPage++;

    final newItems = await ref.read(getScansUseCaseProvider).call(page: _currentPage);
    if (newItems.isEmpty) {
      _hasMore = false;
      return;
    }

    state = AsyncData([...current, ...newItems]);
  }

  Future<void> refresh() async {
    _currentPage = 0;
    _hasMore = true;
    state = const AsyncLoading();
    state = await AsyncValue.guard(
      () => ref.read(getScansUseCaseProvider).call(page: 0),
    );
  }

  Future<void> deleteScan(String scanId, {String? imageUrl}) async {
    await ref.read(deleteScanUseCaseProvider).call(scanId, imageUrl: imageUrl);
    state = AsyncData(
      state.valueOrNull?.where((s) => s.id != scanId).toList() ?? [],
    );
  }
}

final historyProvider =
    AsyncNotifierProvider<HistoryNotifier, List<ScanEntity>>(HistoryNotifier.new);
