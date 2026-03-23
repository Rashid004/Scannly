import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../data/repositories/scan_repository.dart';
import '../../../data/models/scan_model.dart';
import '../../../presentation/providers/history_provider.dart';
import '../../../presentation/providers/scan_provider.dart';
import '../../../shared/widgets/error_view.dart';
import '../../../shared/widgets/loading_widget.dart';

final _scanDetailProvider = FutureProvider.family<ScanModel, String>((ref, scanId) async {
  return ref.read(scanRepositoryProvider).getScanById(scanId);
});

class HistoryDetailScreen extends ConsumerWidget {
  final String scanId;

  const HistoryDetailScreen({super.key, required this.scanId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scanAsync = ref.watch(_scanDetailProvider(scanId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Scan Detail'),
        actions: [
          scanAsync.whenOrNull(
            data: (scan) => IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () => _deleteScan(context, ref, scan),
            ),
          ) ?? const SizedBox.shrink(),
        ],
      ),
      body: scanAsync.when(
        loading: () => const LoadingWidget(),
        error: (e, _) => ErrorView(message: e.toString()),
        data: (scan) => SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Image
              if (scan.imageUrl != null)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CachedNetworkImage(
                    imageUrl: scan.imageUrl!,
                    width: double.infinity,
                    height: 200,
                    fit: BoxFit.cover,
                  ),
                ),

              const SizedBox(height: 16),

              // Date
              Row(
                children: [
                  Icon(Icons.calendar_today_outlined,
                      size: 16, color: AppColors.subtleLight),
                  const SizedBox(width: 6),
                  Text(
                    DateFormatter.dateTime(scan.createdAt),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.subtleLight,
                        ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Summary
              if (scan.summary != null) ...[
                _SectionTitle(title: 'Summary'),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withOpacity(0.06),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.primary.withOpacity(0.2)),
                  ),
                  child: Text(scan.summary!,
                      style: Theme.of(context).textTheme.bodyMedium),
                ),
                const SizedBox(height: 20),
              ],

              // Tasks
              if (scan.tasks.isNotEmpty) ...[
                _SectionTitle(title: 'Tasks (${scan.tasks.length})'),
                const SizedBox(height: 8),
                ...scan.tasks.map((task) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Icon(
                            task.isCompleted
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            size: 18,
                            color: task.isCompleted
                                ? AppColors.success
                                : AppColors.subtleLight,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(task.title,
                                style: Theme.of(context).textTheme.bodyMedium),
                          ),
                        ],
                      ),
                    )),
                const SizedBox(height: 20),
              ],

              // Raw text
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _SectionTitle(title: 'Extracted Text'),
                  IconButton(
                    icon: const Icon(Icons.copy_outlined, size: 18),
                    tooltip: 'Copy',
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: scan.rawText));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Copied to clipboard')),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Theme.of(context).dividerColor),
                ),
                child: Text(
                  scan.rawText,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        height: 1.6,
                      ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _deleteScan(BuildContext context, WidgetRef ref, ScanModel scan) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Scan'),
        content: const Text('This will permanently delete this scan and its tasks.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && scan.id != null && context.mounted) {
      await ref.read(historyProvider.notifier).deleteScan(scan.id!, imageUrl: scan.imageUrl);
      if (context.mounted) Navigator.of(context).pop();
    }
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;

  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(title, style: Theme.of(context).textTheme.titleMedium);
  }
}
