import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/app_colors.dart';
import '../viewmodels/notification_settings_viewmodel.dart';

class NotificationSettingsScreen extends StatelessWidget {
  const NotificationSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<NotificationSettingsViewModel>(
      builder: (context, viewModel, child) {
        if (viewModel.isLoading) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.black, width: 1.5),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.arrow_back, color: Colors.black, size: 20),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: Colors.black,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Budget Alerts Section
          _buildSectionHeader('Budget Alerts'),
          const SizedBox(height: 12),
          _buildSettingTile(
            title: 'Budget Warnings',
            subtitle: 'Get notified when you reach 80% of your budget',
            value: viewModel.budgetAlerts,
            onChanged: viewModel.updateBudgetAlerts,
          ),
          
          const SizedBox(height: 24),
          
          // Transaction Alerts Section
          _buildSectionHeader('Transaction Alerts'),
          const SizedBox(height: 12),
          _buildSettingTile(
            title: 'New Transactions',
            subtitle: 'Notify when SMS transactions are imported',
            value: viewModel.transactionAlerts,
            onChanged: viewModel.updateTransactionAlerts,
          ),
          const SizedBox(height: 12),
          _buildSettingTile(
            title: 'Daily Summary',
            subtitle: 'Get a daily summary of your transactions',
            value: viewModel.dailySummary,
            onChanged: viewModel.updateDailySummary,
          ),
          
          const SizedBox(height: 24),
          
          // Backup Alerts Section
          _buildSectionHeader('Backup Alerts'),
          const SizedBox(height: 12),
          _buildSettingTile(
            title: 'Backup Status',
            subtitle: 'Get notified about backup success or failures',
            value: viewModel.backupAlerts,
            onChanged: viewModel.updateBackupAlerts,
          ),
          
          const SizedBox(height: 24),
          
          // Financial Insights Section
          _buildSectionHeader('Financial Insights'),
          const SizedBox(height: 12),
          _buildSettingTile(
            title: 'Weekly Insights',
            subtitle: 'Receive weekly spending insights and tips',
            value: viewModel.weeklyInsights,
            onChanged: viewModel.updateWeeklyInsights,
          ),
          const SizedBox(height: 12),
          _buildSettingTile(
            title: 'Monthly Reports',
            subtitle: 'Get monthly financial reports and comparisons',
            value: viewModel.monthlyReports,
            onChanged: viewModel.updateMonthlyReports,
          ),
          
          const SizedBox(height: 32),
          
          // Info card
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.info_outline, color: AppColors.primary, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Notifications help you stay on top of your finances. You can always change these settings later.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: Colors.black87,
      ),
    );
  }

  Widget _buildSettingTile({
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: SwitchListTile(
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
          ),
        ),
        value: value,
        onChanged: onChanged,
        activeThumbColor: AppColors.primary,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }
}
