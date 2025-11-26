import 'dart:io';
import 'dart:convert';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:googleapis/drive/v3.dart' as drive;
import 'package:extension_google_sign_in_as_googleapis_auth/extension_google_sign_in_as_googleapis_auth.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as path;
import 'package:archive/archive_io.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';
import 'notification_service.dart';

enum BackupFrequency {
  off('Off'),
  manual('Only when I tap "Create Backup"'),
  daily('Daily'),
  weekly('Weekly'),
  monthly('Monthly');

  final String label;
  const BackupFrequency(this.label);
}

class BackupService {
  // The specific scope for the hidden App Data folder
  final _googleSignIn = GoogleSignIn(
    scopes: [drive.DriveApi.driveAppdataScope],
  );

  GoogleSignInAccount? _currentUser;
  
  // Get the logged-in user
  GoogleSignInAccount? get currentUser => _currentUser;
  bool get isSignedIn => _currentUser != null;

  /// Initialize and check if user is already signed in
  Future<void> initialize() async {
    try {
      _currentUser = await _googleSignIn.signInSilently();
    } catch (e) {
      // Silent sign-in failed - user will need to sign in manually
    }
  }

  /// Sign in to Google Drive
  Future<GoogleSignInAccount?> signIn() async {
    try {
      _currentUser = await _googleSignIn.signIn();
      return _currentUser;
    } catch (e) {
      return null;
    }
  }

  /// Sign out from Google Drive
  Future<void> signOut() async {
    try {
      await _googleSignIn.disconnect();
      _currentUser = null;
    } catch (e) {
      // Error signing out - continue silently
    }
  }

  /// Switch Google accounts (sign out and sign in with different account)
  Future<GoogleSignInAccount?> switchAccount() async {
    try {
      await _googleSignIn.disconnect();
      _currentUser = await _googleSignIn.signIn();
      return _currentUser;
    } catch (e) {
      return null;
    }
  }

  /// Get current backup frequency setting
  Future<BackupFrequency> getBackupFrequency() async {
    final prefs = await SharedPreferences.getInstance();
    final frequencyString = prefs.getString('backup_frequency') ?? 'monthly';
    return BackupFrequency.values.firstWhere(
      (e) => e.name == frequencyString,
      orElse: () => BackupFrequency.monthly,
    );
  }

  /// Set backup frequency
  Future<void> setBackupFrequency(BackupFrequency frequency) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('backup_frequency', frequency.name);
  }

  /// Get last backup timestamp
  Future<DateTime?> getLastBackupTime() async {
    final prefs = await SharedPreferences.getInstance();
    final timestamp = prefs.getInt('last_backup_time');
    return timestamp != null ? DateTime.fromMillisecondsSinceEpoch(timestamp) : null;
  }

  /// Update last backup timestamp
  Future<void> _updateLastBackupTime() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('last_backup_time', DateTime.now().millisecondsSinceEpoch);
  }

  /// Check if automatic backup is due based on frequency setting
  Future<bool> isBackupDue() async {
    final frequency = await getBackupFrequency();
    if (frequency == BackupFrequency.off || frequency == BackupFrequency.manual) {
      return false;
    }

    final lastBackup = await getLastBackupTime();
    if (lastBackup == null) return true; // Never backed up

    final now = DateTime.now();
    final difference = now.difference(lastBackup);

    switch (frequency) {
      case BackupFrequency.daily:
        return difference.inDays >= 1;
      case BackupFrequency.weekly:
        return difference.inDays >= 7;
      case BackupFrequency.monthly:
        return difference.inDays >= 30;
      default:
        return false;
    }
  }

  /// Open Google Drive storage management page
  Future<void> openManageStorage() async {
    const url = 'https://one.google.com/storage';
    final uri = Uri.parse(url);
    try {
      if (await canLaunchUrl(uri)) {
        await launchUrl(uri, mode: LaunchMode.externalApplication);
      } else {
      }
    } catch (e) {
      // Error launching URL - continue silently
    }
  }

  /// Format storage size in human-readable format
  String _formatStorageSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  /// Get Google Drive storage quota information
  Future<Map<String, dynamic>?> getStorageQuota() async {
    if (_currentUser == null) return null;

    try {
      final httpClient = await _googleSignIn.authenticatedClient();
      if (httpClient == null) return null;

      final driveApi = drive.DriveApi(httpClient);
      final about = await driveApi.about.get($fields: 'storageQuota');

      if (about.storageQuota == null) return null;

      final quota = about.storageQuota!;
      final limit = quota.limit != null ? int.parse(quota.limit!) : 0;
      final usage = quota.usage != null ? int.parse(quota.usage!) : 0;

      // Convert bytes to GB
      final limitGB = limit / (1024 * 1024 * 1024);
      final usageGB = usage / (1024 * 1024 * 1024);

      return {
        'limitGB': limitGB,
        'usageGB': usageGB,
        'limitFormatted': _formatStorageSize(limit),
        'usageFormatted': _formatStorageSize(usage),
        'percentUsed': limit > 0 ? (usage / limit * 100).toStringAsFixed(0) : '0',
      };
    } catch (e) {
      return null;
    }
  }

  /// CREATE BACKUP (Upload to Google Drive)
  /// NOTE: This needs to be updated to backup Firestore data instead of Hive boxes
  /// For now, this only backs up settings (SharedPreferences)
  Future<void> backupData() async {
    if (_currentUser == null) {
      throw Exception('Not signed in to Google Drive');
    }

    try {
      // Get the authenticated HTTP client
      final httpClient = await _googleSignIn.authenticatedClient();
      if (httpClient == null) {
        throw Exception('Failed to get authenticated client');
      }

      final driveApi = drive.DriveApi(httpClient);

      // Get app directory
      final appDir = await getApplicationDocumentsDirectory();
      
      // Create a timestamped backup file
      final timestamp = DateFormat('yyyy-MM-dd_HH-mm-ss').format(DateTime.now());
      final zipPath = path.join(appDir.path, 'yabike_backup_$timestamp.zip');
      
      // Create zip file
      final encoder = ZipFileEncoder();
      encoder.create(zipPath);
      
      // TODO: Export Firestore data (wallets, transactions, budgets) to JSON
      // For now, we only backup settings which are in SharedPreferences
      // Firestore data is already backed up in the cloud, but we can export it for offline backup
      
      // Export SharedPreferences settings
      final prefs = await SharedPreferences.getInstance();
      final settingsData = <String, dynamic>{};
      final keys = prefs.getKeys();
      for (final key in keys) {
        final value = prefs.get(key);
        if (value != null) {
          settingsData[key] = value;
        }
      }
      
      // Write settings to a JSON file
      final settingsFile = File(path.join(appDir.path, 'settings.json'));
      await settingsFile.writeAsString(
        const JsonEncoder.withIndent('  ').convert(settingsData),
      );
      encoder.addFile(settingsFile);
      
      encoder.close();
      
      final zipFile = File(zipPath);

      // Update last backup timestamp
      await _updateLastBackupTime();

      // Check if backup already exists
      final fileList = await driveApi.files.list(
        spaces: 'appDataFolder', 
        q: "name = 'yabike_backup.zip'",
      );

      final driveFile = drive.File();
      driveFile.name = 'yabike_backup.zip';
      driveFile.description = 'YaBike backup created on $timestamp';
      
      if (fileList.files != null && fileList.files!.isNotEmpty) {
        // Update existing file
        final fileId = fileList.files!.first.id!;
        await driveApi.files.update(
          driveFile,
          fileId,
          uploadMedia: drive.Media(zipFile.openRead(), zipFile.lengthSync()),
        );
      } else {
        // Create new file
        driveFile.parents = ['appDataFolder']; // Hidden folder
        await driveApi.files.create(
          driveFile,
          uploadMedia: drive.Media(zipFile.openRead(), zipFile.lengthSync()),
        );
      }
      
      // Cleanup local zip
      if (zipFile.existsSync()) {
        zipFile.deleteSync();
      }
      
      // Notify success
      await NotificationService().notifyBackupSuccess();
    } catch (e) {
      
      // Provide user-friendly error message
      String errorMessage = _getUserFriendlyErrorMessage(e.toString());
      await NotificationService().notifyBackupFailure(errorMessage);
      rethrow;
    }
  }

  /// Get user-friendly error message from exception
  String _getUserFriendlyErrorMessage(String error) {
    if (error.contains('403') && error.contains('Google Drive API')) {
      return 'Google Drive API is not enabled. Please enable it in Google Cloud Console:\n\n'
          '1. Go to: https://console.developers.google.com/apis/library/drive.googleapis.com\n'
          '2. Select your project\n'
          '3. Click "Enable"\n'
          '4. Wait a few minutes, then try again';
    } else if (error.contains('403')) {
      return 'Permission denied. Please check:\n\n'
          '1. Google Drive API is enabled\n'
          '2. You are signed in with the correct account\n'
          '3. You have granted necessary permissions';
    } else if (error.contains('network') || error.contains('timeout')) {
      return 'Network error. Please check your internet connection and try again.';
    } else if (error.contains('401') || error.contains('unauthorized')) {
      return 'Authentication failed. Please sign in again to Google Drive.';
    } else {
      return 'Backup failed: ${error.length > 100 ? '${error.substring(0, 100)}...' : error}';
    }
  }

  /// RESTORE DATA (Download from Google Drive)
  Future<void> restoreData() async {
    if (_currentUser == null) {
      throw Exception('Not signed in to Google Drive');
    }

    try {
      final httpClient = await _googleSignIn.authenticatedClient();
      if (httpClient == null) {
        throw Exception('Failed to get authenticated client');
      }
      
      final driveApi = drive.DriveApi(httpClient);

      // Find the backup file
      final fileList = await driveApi.files.list(
        spaces: 'appDataFolder',
        q: "name = 'yabike_backup.zip'",
      );

      if (fileList.files == null || fileList.files!.isEmpty) {
        throw Exception('No backup found on Google Drive');
      }

      final fileId = fileList.files!.first.id!;

      // Download the file
      final drive.Media media = await driveApi.files.get(
        fileId,
        downloadOptions: drive.DownloadOptions.fullMedia,
      ) as drive.Media;

      final appDir = await getApplicationDocumentsDirectory();
      final zipPath = path.join(appDir.path, 'restored_yabike.zip');
      final saveFile = File(zipPath);
      
      // Download to file
      final List<int> dataStore = [];
      await for (var data in media.stream) {
        dataStore.addAll(data);
      }
      
      await saveFile.writeAsBytes(dataStore);

      // Unzip and restore
      final bytes = saveFile.readAsBytesSync();
      final archive = ZipDecoder().decodeBytes(bytes);

      for (var file in archive) {
        if (file.isFile && file.name.endsWith('.json')) {
          // Restore settings from JSON
          if (file.name == 'settings.json') {
            final jsonContent = utf8.decode(file.content as List<int>);
            final settingsData = jsonDecode(jsonContent) as Map<String, dynamic>;
            final prefs = await SharedPreferences.getInstance();
            
            for (final entry in settingsData.entries) {
              final key = entry.key;
              final value = entry.value;
              
              if (value is bool) {
                await prefs.setBool(key, value);
              } else if (value is int) {
                await prefs.setInt(key, value);
              } else if (value is double) {
                await prefs.setDouble(key, value);
              } else if (value is String) {
                await prefs.setString(key, value);
              } else if (value is List) {
                await prefs.setStringList(key, value.cast<String>());
              }
            }
          }
        }
      }
      
      // Cleanup
      if (saveFile.existsSync()) {
        saveFile.deleteSync();
      }
      
      
      // TODO: Restore Firestore data if exported in backup
      // For now, Firestore data is already in the cloud and will sync automatically
    } catch (e) {
      rethrow;
    }
  }
  
  /// Get backup info from Google Drive
  Future<Map<String, dynamic>?> getBackupInfo() async {
    if (_currentUser == null) return null;

    try {
      final httpClient = await _googleSignIn.authenticatedClient();
      if (httpClient == null) return null;
      
      final driveApi = drive.DriveApi(httpClient);

      final fileList = await driveApi.files.list(
        spaces: 'appDataFolder',
        q: "name = 'yabike_backup.zip'",
        $fields: 'files(id, name, size, modifiedTime, description)',
      );

      if (fileList.files == null || fileList.files!.isEmpty) {
        return null;
      }

      final file = fileList.files!.first;
      return {
        'exists': true,
        'size': file.size != null ? (int.parse(file.size!) / 1024).toStringAsFixed(2) : 'Unknown',
        'lastModified': file.modifiedTime,
        'description': file.description,
      };
    } catch (e) {
      return null;
    }
  }

  /// Check if a backup exists on Google Drive
  Future<bool> hasBackup() async {
    if (_currentUser == null) return false;
    
    try {
      final info = await getBackupInfo();
      return info != null && info['exists'] == true;
    } catch (e) {
      return false;
    }
  }

  /// Reopen all Hive boxes after restore
  /// NOTE: This method is deprecated since we're using Firestore now
  /// Settings are restored via SharedPreferences
  @Deprecated('No longer needed - using Firestore and SharedPreferences')
  Future<void> reopenHiveBoxes() async {
    // No-op: Settings are restored via SharedPreferences
    // Firestore data syncs automatically
  }

  /// Delete backup from Google Drive
  Future<void> deleteBackup() async {
    if (_currentUser == null) {
      throw Exception('Not signed in to Google Drive');
    }

    try {
      final httpClient = await _googleSignIn.authenticatedClient();
      if (httpClient == null) {
        throw Exception('Failed to get authenticated client');
      }
      
      final driveApi = drive.DriveApi(httpClient);

      final fileList = await driveApi.files.list(
        spaces: 'appDataFolder',
        q: "name = 'yabike_backup.zip'",
      );

      if (fileList.files != null && fileList.files!.isNotEmpty) {
        final fileId = fileList.files!.first.id!;
        await driveApi.files.delete(fileId);
      }
    } catch (e) {
      rethrow;
    }
  }
}
