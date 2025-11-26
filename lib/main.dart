import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:permission_handler/permission_handler.dart';
import 'app.dart';
import 'data/services/backup_service.dart';
import 'data/services/sms_rescan_service.dart';
import 'data/services/notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase
  try {
    await Firebase.initializeApp();
  } catch (e) {
    // This is when Firebase initialization failed 
    // The app will still launch but Firebase features will not work
  }

  // Initialize notification service
  await NotificationService().initialize();

  // Check and perform automatic backup if due
  _checkAndPerformAutomaticBackup();

  // Scan for new SMS transactions on app startup
  _scanForNewTransactions();

  runApp(const YaBikeApp());
}

/// Check if automatic backup is due and perform it in the background
void _checkAndPerformAutomaticBackup() async {
  try {
    final BackupService backupService = BackupService();
    await backupService.initialize();
    
    // Only attempt backup if user is signed in and backup is due
    if (backupService.isSignedIn && await backupService.isBackupDue()) {
      await backupService.backupData();
    }
  } catch (e) {
    // Fail silently - don't interrupt app startup
  }
}

/// Scan for new SMS transactions on app startup
void _scanForNewTransactions() async {
  try {
    // Check if SMS permission is granted
    final status = await Permission.sms.status;
    if (!status.isGranted) {
      return;
    }

    final smsRescanService = SmsRescanService();
    await smsRescanService.rescanAndImportNewTransactions(
      requestPermission: false, // Don't request on startup, user can do it from settings
    );
  } catch (e) {
    // Fail silently - don't interrupt app startup
  }
}
