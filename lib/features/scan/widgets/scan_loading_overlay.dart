import 'package:flutter/material.dart';
import '../../../core/theme/app_colors.dart';
import '../../../presentation/providers/scan_provider.dart';

class ScanLoadingOverlay extends StatelessWidget {
  final ScanStep step;

  const ScanLoadingOverlay({super.key, required this.step});

  String get _message {
    switch (step) {
      case ScanStep.pickingImage:
        return 'Preparing image...';
      case ScanStep.uploading:
        return 'Uploading image...';
      case ScanStep.ocr:
        return 'Extracting text...';
      case ScanStep.aiSummary:
        return 'Generating AI summary...';
      default:
        return 'Processing...';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.black.withOpacity(0.6),
      child: Center(
        child: Container(
          margin: const EdgeInsets.all(32),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(color: AppColors.primary),
              const SizedBox(height: 24),
              Text(
                _message,
                style: Theme.of(context).textTheme.titleMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'This may take a few seconds',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.subtleLight,
                    ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
