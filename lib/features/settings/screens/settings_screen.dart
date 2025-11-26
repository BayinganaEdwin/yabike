import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/routes/app_routes.dart';
import '../../../data/services/auth_service.dart';
import '../../../data/services/sms_rescan_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('Settings', style: theme.appBarTheme.titleTextStyle),
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Profile Section
            // _buildProfileSection(context),
            // const SizedBox(height: 24),
            
            // Settings Menu
            _buildSettingsMenu(context),
            
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsMenu(BuildContext context) {
    final menuItems = [
      _SettingsMenuItem(
        icon: Icons.category,
        title: 'Categories',
        subtitle: 'Manage transaction categories',
        onTap: () => _navigateToCategories(context),
      ),
      _SettingsMenuItem(
        icon: Icons.account_balance_wallet,
        title: 'Wallets',
        subtitle: 'Manage your wallets',
        onTap: () => Navigator.pushNamed(context, AppRoutes.walletSettings),
      ),
      // _SettingsMenuItem(
      //   icon: Icons.notifications,
      //   title: 'Notification Inbox',
      //   subtitle: 'View your notifications',
      //   badge: _unreadCount,
      //   onTap: () async {
      //     await Navigator.pushNamed(context, AppRoutes.notificationInbox);
      //     _loadUnreadCount(); // Refresh count after returning
      //   },
      // ),
      _SettingsMenuItem(
        icon: Icons.notifications,
        title: 'Notification',
        subtitle: 'Manage notification preferences',
        onTap: () => Navigator.pushNamed(context, AppRoutes.notifications),
      ),
      _SettingsMenuItem(
        icon: Icons.security,
        title: 'Security',
        subtitle: 'PIN and biometric authentication',
        onTap: () => Navigator.pushNamed(context, AppRoutes.security),
      ),
      _SettingsMenuItem(
        icon: Icons.sms,
        title: 'SMS Permissions',
        subtitle: 'Manage SMS access for transaction import',
        onTap: () => _handleSmsPermission(context),
      ),
      // _SettingsMenuItem(
      //   icon: Icons.palette,
      //   title: 'Appearance',
      //   subtitle: 'Theme and display settings',
      //   onTap: () {
      //     // TODO: Navigate to appearance settings
      //   },
      // ),
      _SettingsMenuItem(
        icon: Icons.backup,
        title: 'Data Management',
        subtitle: 'Backup and restore data',
        onTap: () => _navigateToBackup(context),
      ),
      _SettingsMenuItem(
        icon: Icons.logout,
        title: 'Sign Out',
        subtitle: 'Sign out of your account',
        onTap: () => _handleSignOut(context),
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
       
        ...menuItems.map((item) => _buildMenuItem(context, item)),
      ],
    );
  }

  Widget _buildMenuItem(BuildContext context, _SettingsMenuItem item) {
    final theme = Theme.of(context);
    final isLogout = item.title == 'Sign Out';
    
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isLogout ? AppColors.error.withValues(alpha: 0.3) : AppColors.grayPrimary,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppColors.primary100,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  item.icon,
                  color: isLogout ? AppColors.error : AppColors.primary,
                  size: 20,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                              color: isLogout ? AppColors.error : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
                size: 20,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _navigateToCategories(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.categories);
  }

  void _navigateToBackup(BuildContext context) {
    Navigator.pushNamed(context, AppRoutes.backup);
  }

  Future<void> _handleSmsPermission(BuildContext context) async {
    // Capture context-dependent values before async operations
    final capturedContext = context;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    
    // Check current permission status
    final status = await Permission.sms.status;
    
    if (status.isGranted) {
      // Permission already granted - show info and option to rescan
      if (!mounted) return;
      final shouldRescan = await showDialog<bool>(
        // ignore: use_build_context_synchronously
        context: capturedContext,
        builder: (context) => AlertDialog(
          title: const Text('SMS Permission Granted'),
          content: const Text(
            'SMS permission is already granted. Would you like to rescan your messages for new transactions?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Rescan'),
            ),
          ],
        ),
      );
      
      if (shouldRescan != true) return;
      if (!mounted) return;
      
      // Show loading
      showDialog(
        // ignore: use_build_context_synchronously
        context: capturedContext,
          barrierDismissible: false,
          builder: (context) => const Center(
            child: CircularProgressIndicator(),
          ),
        );
        
        try {
          final smsRescanService = SmsRescanService();
          final newCount = await smsRescanService.rescanAndImportNewTransactions(
            requestPermission: false, // Already granted
          );
          
          if (mounted) {
            navigator.pop(); // Close loading
            
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  newCount > 0
                      ? 'Found $newCount new transaction(s)'
                      : 'No new transactions found',
                ),
                backgroundColor: newCount > 0 ? AppColors.success : AppColors.textSecondary,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            navigator.pop(); // Close loading
            messenger.showSnackBar(
              SnackBar(
                content: Text('Error scanning SMS: $e'),
                backgroundColor: AppColors.error,
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
    } else if (status.isDenied) {
      // Permission denied - request it
      if (!mounted) return;
      final result = await showDialog<bool>(
        // ignore: use_build_context_synchronously
        context: capturedContext,
        builder: (context) => AlertDialog(
          title: const Text('SMS Permission Required'),
          content: const Text(
            'SMS permission is required to automatically import transactions from your bank SMS messages. '
            'This allows the app to detect and add transactions without manual entry.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Grant Permission'),
            ),
          ],
        ),
      );
      
      if (result != true) return;
      if (!mounted) return;
      
      final newStatus = await Permission.sms.request();
      
      if (!mounted) return;
      if (newStatus.isGranted) {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('SMS permission granted! The app will now scan for transactions.'),
            backgroundColor: AppColors.success,
            behavior: SnackBarBehavior.floating,
          ),
        );
        
        // Automatically rescan after granting permission
        final smsRescanService = SmsRescanService();
        await smsRescanService.rescanAndImportNewTransactions(
          requestPermission: false,
        );
      } else {
        if (!mounted) return;
        messenger.showSnackBar(
          const SnackBar(
            content: Text('SMS permission was denied. You can enable it later in settings.'),
            backgroundColor: AppColors.warning,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } else if (status.isPermanentlyDenied) {
      // Permission permanently denied - open settings
      if (!mounted) return;
      final shouldOpen = await showDialog<bool>(
        // ignore: use_build_context_synchronously
        context: capturedContext,
        builder: (context) => AlertDialog(
          title: const Text('SMS Permission Denied'),
          content: const Text(
            'SMS permission has been permanently denied. Please enable it in your device settings to use automatic transaction import.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Open Settings'),
            ),
          ],
        ),
      );
      
      if (shouldOpen == true) {
        await openAppSettings();
        // No context usage after this, so no check needed
      }
    }
  }

  Future<void> _handleSignOut(BuildContext context) async {
    // Capture context-dependent values before async operations
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    
    // Show confirmation dialog
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Sign Out'),
        content: const Text('Are you sure you want to sign out?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: AppColors.error,
            ),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirm != true) return;
    if (!mounted) return;
    
    // Show loading indicator
    showDialog(
      // ignore: use_build_context_synchronously
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );
    
    try {
      // Use AuthService directly to ensure sign out works regardless of provider setup
      final authService = AuthService();
      await authService.signOut();
      
      if (!mounted) return;
      // Close loading dialog
      navigator.pop();
      
      if (!mounted) return;
      // Navigate to login screen and clear navigation stack
      navigator.pushNamedAndRemoveUntil(
        AppRoutes.login,
        (route) => false,
      );
    } catch (e) {
      if (!mounted) return;
      // Close loading dialog
      navigator.pop();
      
      if (!mounted) return;
      // Show error message
      messenger.showSnackBar(
        SnackBar(
          content: Text('Failed to sign out: ${e.toString()}'),
          backgroundColor: AppColors.error,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }
}

class _SettingsMenuItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  _SettingsMenuItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}

