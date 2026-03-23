import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/repositories/scan_repository.dart';
import '../../data/repositories/subscription_repository.dart';
import '../../data/repositories/task_repository.dart';
import '../../data/services/ai_service.dart';
import '../../data/services/ocr_service.dart';
import '../../domain/entities/scan_entity.dart';
import '../../domain/entities/task_entity.dart';
import '../../domain/usecases/scan/generate_summary_usecase.dart';
import '../../domain/usecases/scan/perform_ocr_usecase.dart';
import '../../domain/usecases/scan/save_scan_usecase.dart';
import 'auth_provider.dart';

// ─── Scan pipeline step ───────────────────────────────────────────────────────

enum ScanStep { idle, pickingImage, uploading, ocr, aiSummary, done, saved }

class ScanState {
  final ScanStep step;
  final File? pickedImage;
  final String? rawText;
  final String? summary;
  final List<String> extractedTaskTitles;
  final ScanEntity? savedScan;
  final String? errorMessage;

  const ScanState({
    this.step = ScanStep.idle,
    this.pickedImage,
    this.rawText,
    this.summary,
    this.extractedTaskTitles = const [],
    this.savedScan,
    this.errorMessage,
  });

  bool get hasError => errorMessage != null;
  bool get isProcessing => step != ScanStep.idle && step != ScanStep.done && step != ScanStep.saved;

  ScanState copyWith({
    ScanStep? step,
    File? pickedImage,
    String? rawText,
    String? summary,
    List<String>? extractedTaskTitles,
    ScanEntity? savedScan,
    String? errorMessage,
  }) {
    return ScanState(
      step: step ?? this.step,
      pickedImage: pickedImage ?? this.pickedImage,
      rawText: rawText ?? this.rawText,
      summary: summary ?? this.summary,
      extractedTaskTitles: extractedTaskTitles ?? this.extractedTaskTitles,
      savedScan: savedScan ?? this.savedScan,
      errorMessage: errorMessage,
    );
  }
}

// ─── Repository / service providers ──────────────────────────────────────────

final scanRepositoryProvider = Provider((_) => ScanRepository());
final taskRepositoryProvider = Provider((_) => TaskRepository());
final subscriptionRepositoryProvider = Provider((_) => SubscriptionRepository());
final ocrServiceProvider = Provider((_) => OcrService());
final aiServiceProvider = Provider((_) => AiService());

final performOcrUseCaseProvider = Provider((ref) {
  return PerformOcrUseCase(
    ref.read(ocrServiceProvider),
    ref.read(subscriptionRepositoryProvider),
  );
});

final generateSummaryUseCaseProvider = Provider((ref) {
  return GenerateSummaryUseCase(ref.read(aiServiceProvider));
});

final saveScanUseCaseProvider = Provider((ref) {
  return SaveScanUseCase(
    ref.read(scanRepositoryProvider),
    ref.read(taskRepositoryProvider),
  );
});

// ─── Scan notifier ────────────────────────────────────────────────────────────

class ScanNotifier extends Notifier<ScanState> {
  final _picker = ImagePicker();

  @override
  ScanState build() => const ScanState();

  Future<void> pickImage(ImageSource source) async {
    state = state.copyWith(step: ScanStep.pickingImage, errorMessage: null);

    final xFile = await _picker.pickImage(
      source: source,
      imageQuality: 90,
      maxWidth: 1920,
    );

    if (xFile == null) {
      state = const ScanState(); // User cancelled
      return;
    }

    state = state.copyWith(
      step: ScanStep.ocr,
      pickedImage: File(xFile.path),
    );

    await _runOcr(File(xFile.path));
  }

  Future<void> _runOcr(File file) async {
    try {
      final rawText = await ref.read(performOcrUseCaseProvider).call(file);
      state = state.copyWith(step: ScanStep.aiSummary, rawText: rawText);
      await _runAiSummary(rawText);
    } catch (e) {
      state = state.copyWith(
        step: ScanStep.idle,
        errorMessage: e.toString(),
      );
    }
  }

  Future<void> _runAiSummary(String rawText) async {
    try {
      final result = await ref.read(generateSummaryUseCaseProvider).call(rawText);
      state = state.copyWith(
        step: ScanStep.done,
        summary: result.summary,
        extractedTaskTitles: result.tasks,
      );
    } catch (e) {
      // AI summary failed — still show raw text, just no summary
      state = state.copyWith(
        step: ScanStep.done,
        summary: null,
        extractedTaskTitles: const [],
        errorMessage: 'AI summary unavailable. Text extracted successfully.',
      );
    }
  }

  Future<ScanEntity?> saveScan() async {
    final userId = ref.read(currentUserProvider)?.id;
    if (userId == null || state.rawText == null) return null;

    state = state.copyWith(step: ScanStep.uploading, errorMessage: null);

    try {
      String? imageUrl;
      if (state.pickedImage != null) {
        imageUrl = await ref
            .read(scanRepositoryProvider)
            .uploadImage(state.pickedImage!, userId);
      }

      final tasks = state.extractedTaskTitles.map((title) {
        return TaskEntity(
          userId: userId,
          title: title,
          createdAt: DateTime.now(),
        );
      }).toList();

      final scan = ScanEntity(
        userId: userId,
        imageUrl: imageUrl,
        rawText: state.rawText!,
        summary: state.summary,
        tasks: tasks,
        createdAt: DateTime.now(),
      );

      final saved = await ref.read(saveScanUseCaseProvider).call(scan);
      state = state.copyWith(step: ScanStep.saved, savedScan: saved);
      return saved;
    } catch (e) {
      state = state.copyWith(
        step: ScanStep.done,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  void reset() => state = const ScanState();
}

final scanProvider = NotifierProvider<ScanNotifier, ScanState>(ScanNotifier.new);
