import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/app_colors.dart';
import '../../../data/services/local_storage_service.dart';
import '../../../presentation/providers/auth_provider.dart';
import '../../../shared/widgets/app_snackbar.dart';

final _themeProvider = StateProvider<String>((ref) => LocalStorageService.theme);

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTheme = ref.watch(_themeProvider);
    final notificationsEnabled = LocalStorageService.notificationsEnabled;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          const _SettingsHeader(title: 'Appearance'),
          ListTile(
            leading: const Icon(Icons.dark_mode_outlined),
            title: const Text('Theme'),
            trailing: DropdownButton<String>(
              value: currentTheme,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(value: 'system', child: Text('System')),
                DropdownMenuItem(value: 'light', child: Text('Light')),
                DropdownMenuItem(value: 'dark', child: Text('Dark')),
              ],
              onChanged: (value) async {
                if (value == null) return;
                await LocalStorageService.setTheme(value);
                ref.read(_themeProvider.notifier).state = value;
              },
            ),
          ),
          const Divider(),
          const _SettingsHeader(title: 'Notifications'),
          SwitchListTile(
            secondary: const Icon(Icons.notifications_outlined),
            title: const Text('Task Reminders'),
            subtitle: const Text('Get reminded 24h before task due dates'),
            value: notificationsEnabled,
            activeColor: AppColors.primary,
            onChanged: (value) {
              LocalStorageService.setNotificationsEnabled(value);
            },
          ),
          const Divider(),
          const _SettingsHeader(title: 'Account'),
          ListTile(
            leading: const Icon(Icons.delete_forever_outlined, color: AppColors.error),
            title: const Text('Delete Account',
                style: TextStyle(color: AppColors.error)),
            onTap: () => _confirmDeleteAccount(context, ref),
          ),
          const SizedBox(height: 40),
          Center(
            child: Text(
              'Scannly v1.0.0',
              style: Theme.of(context)
                  .textTheme
                  .bodySmall
                  ?.copyWith(color: AppColors.subtleLight),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Future<void> _confirmDeleteAccount(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Account'),
        content: const Text(
            'This action is permanent and cannot be undone. All your scans and tasks will be deleted.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      // In production: call Supabase to delete user, then sign out
      AppSnackbar.info(context, 'Contact support to delete your account.');
    }
  }
}

class _SettingsHeader extends StatelessWidget {
  final String title;

  const _SettingsHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.subtleLight,
              letterSpacing: 1.2,
            ),
      ),
    );
  }
}
