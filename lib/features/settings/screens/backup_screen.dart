import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/app_colors.dart';
import '../../../data/services/backup_service.dart';
import '../viewmodels/backup_viewmodel.dart';

class BackupScreen extends StatelessWidget {
  const BackupScreen({super.key});

  Future<void> _restoreBackup(BuildContext context, BackupViewModel viewModel) async {
    final confirm = await _showConfirmDialog(
      context: context,
      title: 'Restore Backup',
      message: 'This will overwrite all your current data and refresh the app. Continue?',
      isDangerous: true,
    );

    if (confirm != true) return;

    final success = await viewModel.restoreBackup();
    if (context.mounted) {
      if (success) {
        _showSnackBar(context, 'Restore successful! Data refreshed.', isError: false);
        Navigator.of(context).pop();
      } else {
        _showSnackBar(context, 'Restore failed: ${viewModel.errorMessage ?? "Unknown error"}');
      }
    }
  }

  Future<void> _deleteBackup(BuildContext context, BackupViewModel viewModel) async {
    final confirm = await _showConfirmDialog(
      context: context,
      title: 'Delete Backup',
      message: 'This will permanently delete your backup from Google Drive. This action cannot be undone. Continue?',
      isDangerous: true,
    );

    if (confirm != true) return;

    final success = await viewModel.deleteBackup();
    if (context.mounted) {
      if (success) {
        _showSnackBar(context, 'Backup deleted successfully', isError: false);
      } else {
        _showSnackBar(context, 'Failed to delete backup: ${viewModel.errorMessage ?? "Unknown error"}');
      }
    }
  }

  Future<void> _onFrequencyChanged(BuildContext context, BackupViewModel viewModel, BackupFrequency? frequency) async {
    if (frequency == null) return;
    
    await viewModel.setFrequency(frequency);
    if (context.mounted) {
      if (frequency == BackupFrequency.off) {
        _showSnackBar(context, 'Automatic backups turned off', isError: false);
      } else {
        _showSnackBar(context, 'Backup frequency set to ${frequency.label}', isError: false);
      }
    }
  }

  Future<bool?> _showConfirmDialog({
    required BuildContext context,
    required String title,
    required String message,
    bool isDangerous = false,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: isDangerous ? Colors.red : AppColors.primary,
            ),
            child: const Text('Continue'),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(BuildContext context, String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : AppColors.primary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<BackupViewModel>(
      builder: (context, viewModel, child) {
        final theme = Theme.of(context);
        final isSignedIn = viewModel.isSignedIn;

        return Scaffold(
          backgroundColor: Colors.grey[50],
          appBar: AppBar(
            title: const Text('Backup & Restore'),
            elevation: 0,
            backgroundColor: Colors.transparent,
          ),
          body: viewModel.isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (!isSignedIn) ...[
                        _buildSignInCard(context, viewModel, theme),
                      ] else ...[
                        // Info card
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.05),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.info_outline,
                                color: AppColors.primary,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  'Your data is backed up to Google Drive and can be restored on any device.',
                                  style: TextStyle(
                                    color: Colors.grey[700],
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // Account info at the top
                        _buildGoogleAccountCard(context, viewModel),
                        const SizedBox(height: 24),

                        // Last Backup Info
                        if (viewModel.backupInfo != null) ...[
                          _buildBackupInfoSection(context, viewModel, theme),
                          const SizedBox(height: 16),
                        ],

                        // Back up button
                        _buildBackupButton(context, viewModel),
                        const SizedBox(height: 24),

                        // Google Storage section
                        Text(
                          'Storage',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildManageStorageLink(context, viewModel, theme),
                        const SizedBox(height: 24),

                        // Settings section
                        Text(
                          'Settings',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildAutomaticBackupsTile(context, viewModel),
                        const SizedBox(height: 32),

                        // Restore button (if backup exists)
                        if (viewModel.backupInfo != null) ...[
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => _restoreBackup(context, viewModel),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                side: BorderSide(color: AppColors.primary, width: 1.5),
                                foregroundColor: AppColors.primary,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              child: const Text(
                                'Restore Backup',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: () => _deleteBackup(context, viewModel),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                side: BorderSide(color: Colors.red, width: 1.5),
                                foregroundColor: Colors.red,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              child: const Text(
                                'Delete Backup',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
        );
      },
    );
  }

  Widget _buildSignInCard(BuildContext context, BackupViewModel viewModel, ThemeData theme) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          Icon(Icons.cloud_upload, size: 64, color: AppColors.primary),
          const SizedBox(height: 16),
          Text(
            'Backup to Google Drive',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Securely backup your data to Google Drive and restore it anytime',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                final success = await viewModel.signIn();
                if (context.mounted) {
                  if (success) {
                    _showSnackBar(context, 'Signed in as ${viewModel.currentUser?.email ?? "user"}', isError: false);
                  } else {
                    _showSnackBar(context, viewModel.errorMessage ?? 'Sign-in cancelled');
                  }
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: const Text('Connect Google Drive'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBackupInfoSection(BuildContext context, BackupViewModel viewModel, ThemeData theme) {
    final size = viewModel.backupInfo!['size'] as String?;

    return FutureBuilder<DateTime?>(
      future: BackupService().getLastBackupTime(),
      builder: (context, snapshot) {
        final lastBackup = snapshot.data;
        
        return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.cloud_done,
                  color: AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Last backup',
                style: TextStyle(
                  color: Colors.black87,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (lastBackup != null) ...[
            _buildInfoRow(
              'Date',
              DateFormat('MMM dd, yyyy').format(lastBackup.toLocal()),
            ),
            const SizedBox(height: 8),
            _buildInfoRow(
              'Time',
              DateFormat('h:mm a').format(lastBackup.toLocal()),
            ),
          ],
          if (size != null && size != '0') ...[
            const SizedBox(height: 8),
            _buildInfoRow('Size', '$size KB'),
          ],
        ],
      ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 14,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            color: Colors.black87,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildBackupButton(BuildContext context, BackupViewModel viewModel) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () async {
          final success = await viewModel.createBackup();
          if (context.mounted) {
            if (success) {
              _showSnackBar(context, 'Backup created successfully!', isError: false);
            } else {
              final errorString = viewModel.errorMessage ?? '';
              if (errorString.contains('403') && errorString.contains('Google Drive API')) {
                _showGoogleDriveApiDialog(context);
              } else {
                final truncatedError = errorString.length > 100 
                    ? '${errorString.substring(0, 100)}...' 
                    : errorString;
                _showSnackBar(context, 'Backup failed: $truncatedError');
              }
            }
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: const Text(
          'Back up',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget _buildManageStorageLink(BuildContext context, BackupViewModel viewModel, ThemeData theme) {
    if (viewModel.storageQuota == null) {
      return const SizedBox.shrink();
    }

    final used = viewModel.storageQuota!['usageFormatted'] as String;
    final total = viewModel.storageQuota!['limitFormatted'] as String;
    final percentUsed = double.tryParse(viewModel.storageQuota!['percentUsed'] as String) ?? 0;
    
    return InkWell(
      onTap: () => BackupService().openManageStorage(),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.cloud_outlined, color: AppColors.primary, size: 22),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Google storage',
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                Icon(Icons.chevron_right, color: Colors.grey[400], size: 22),
              ],
            ),
            const SizedBox(height: 12),
            // Storage bar
            ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: LinearProgressIndicator(
                value: percentUsed / 100,
                minHeight: 8,
                backgroundColor: Colors.grey[200],
                valueColor: AlwaysStoppedAnimation<Color>(
                  percentUsed > 90 ? Colors.red : 
                  percentUsed > 75 ? Colors.orange : 
                  AppColors.primary,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$used of $total used',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                  ),
                ),
                Text(
                  '${percentUsed.toStringAsFixed(0)}%',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGoogleAccountCard(BuildContext context, BackupViewModel viewModel) {
    final email = viewModel.currentUser?.email ?? '';
    
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.primary,
            radius: 24,
            child: Text(
              email.isNotEmpty ? email[0].toUpperCase() : 'U',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  email,
                  style: const TextStyle(
                    fontSize: 15,
                    color: Colors.black87,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Connected',
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () async {
              final success = await viewModel.switchAccount();
              if (context.mounted) {
                if (success) {
                  _showSnackBar(context, 'Switched to ${viewModel.currentUser?.email ?? "account"}', isError: false);
                } else {
                  _showSnackBar(context, viewModel.errorMessage ?? 'Account switch cancelled');
                }
              }
            },
            style: TextButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            ),
            child: const Text(
              'Switch',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAutomaticBackupsTile(BuildContext context, BackupViewModel viewModel) {
    return InkWell(
      onTap: () => _showAutomaticBackupsModal(context, viewModel),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                viewModel.selectedFrequency.label,
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black87,
                ),
              ),
            ),
            Icon(Icons.chevron_right, color: Colors.grey[400], size: 22),
          ],
        ),
      ),
    );
  }

  void _showAutomaticBackupsModal(BuildContext context, BackupViewModel viewModel) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
              child: Text(
                'Automatic backups',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            ...BackupFrequency.values.map((frequency) {
              return RadioListTile<BackupFrequency>(
                title: Text(frequency.label),
                value: frequency,
                // ignore: deprecated_member_use
                groupValue: viewModel.selectedFrequency,
                activeColor: AppColors.primary,
                // ignore: deprecated_member_use
                onChanged: (BackupFrequency? value) {
                  if (value != null) {
                    _onFrequencyChanged(context, viewModel, value);
                    Navigator.pop(context);
                  }
                },
              );
            }),
          ],
        ),
      ),
    );
  }

  void _showGoogleDriveApiDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.info_outline, color: AppColors.primary),
            SizedBox(width: 8),
            Expanded(child: Text('Google Drive API Required')),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'The Google Drive API needs to be enabled for your project to use backup features.',
                style: TextStyle(fontSize: 14),
              ),
              SizedBox(height: 16),
              Text(
                'To enable it:',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              ),
              SizedBox(height: 8),
              Text('1. Go to Google Cloud Console', style: TextStyle(fontSize: 13)),
              Text('2. Select your project', style: TextStyle(fontSize: 13)),
              Text('3. Enable the Google Drive API', style: TextStyle(fontSize: 13)),
              Text('4. Wait a few minutes for it to activate', style: TextStyle(fontSize: 13)),
              Text('5. Try backing up again', style: TextStyle(fontSize: 13)),
              SizedBox(height: 16),
              Text(
                'Note: This is a one-time setup. After enabling, backups will work automatically.',
                style: TextStyle(fontSize: 12, fontStyle: FontStyle.italic, color: AppColors.textSecondary),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              // Open the Google Cloud Console link
              final url = Uri.parse('https://console.developers.google.com/apis/library/drive.googleapis.com');
              if (await canLaunchUrl(url)) {
                await launchUrl(url, mode: LaunchMode.externalApplication);
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            child: const Text('Open Setup Guide'),
          ),
        ],
      ),
    );
  }
}
