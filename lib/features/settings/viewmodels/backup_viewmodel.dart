import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../data/services/backup_service.dart';

class BackupViewModel extends ChangeNotifier {
  final BackupService _backupService = BackupService();

  bool _isLoading = false;
  Map<String, dynamic>? _backupInfo;
  Map<String, dynamic>? _storageQuota;
  BackupFrequency _selectedFrequency = BackupFrequency.monthly;
  String? _errorMessage;

  bool get isLoading => _isLoading;
  Map<String, dynamic>? get backupInfo => _backupInfo;
  Map<String, dynamic>? get storageQuota => _storageQuota;
  BackupFrequency get selectedFrequency => _selectedFrequency;
  String? get errorMessage => _errorMessage;
  bool get isSignedIn => _backupService.isSignedIn;
  GoogleSignInAccount? get currentUser => _backupService.currentUser;

  Future<void> initialize() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _backupService.initialize();
      _selectedFrequency = await _backupService.getBackupFrequency();
      if (_backupService.isSignedIn) {
        await _loadBackupInfo();
      }
    } catch (e) {
      _errorMessage = 'Failed to initialize: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _loadBackupInfo() async {
    try {
      _backupInfo = await _backupService.getBackupInfo();
      _storageQuota = await _backupService.getStorageQuota();
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to load backup info: $e';
      notifyListeners();
    }
  }

  Future<bool> signIn() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final account = await _backupService.signIn();
      if (account != null) {
        await _loadBackupInfo();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Failed to sign in: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> switchAccount() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final account = await _backupService.switchAccount();
      if (account != null) {
        await _loadBackupInfo();
        return true;
      }
      return false;
    } catch (e) {
      _errorMessage = 'Failed to switch account: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _backupService.signOut();
      _backupInfo = null;
      _storageQuota = null;
    } catch (e) {
      _errorMessage = 'Failed to sign out: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> createBackup() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _backupService.backupData();
      await _loadBackupInfo();
      return true;
    } catch (e) {
      _errorMessage = e.toString();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> restoreBackup() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _backupService.restoreData();
      await _loadBackupInfo();
      return true;
    } catch (e) {
      _errorMessage = 'Failed to restore: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> deleteBackup() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _backupService.deleteBackup();
      _backupInfo = null;
      return true;
    } catch (e) {
      _errorMessage = 'Failed to delete backup: $e';
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> setFrequency(BackupFrequency frequency) async {
    _selectedFrequency = frequency;
    await _backupService.setBackupFrequency(frequency);
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> refresh() async {
    await _loadBackupInfo();
  }
}

