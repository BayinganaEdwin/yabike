import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import '../../../data/services/security_service.dart';

class SecuritySettingsViewModel extends ChangeNotifier {
  final SecurityService _securityService = SecurityService();

  bool _isPinSet = false;
  bool _isBiometricEnabled = false;
  bool _isBiometricAvailable = false;
  List<BiometricType> _availableBiometrics = [];
  bool _isLoading = true;
  bool _authenticating = false;
  String? _biometricStatusMessage;

  bool get isPinSet => _isPinSet;
  bool get isBiometricEnabled => _isBiometricEnabled;
  bool get isBiometricAvailable => _isBiometricAvailable;
  List<BiometricType> get availableBiometrics => _availableBiometrics;
  bool get isLoading => _isLoading;
  bool get authenticating => _authenticating;
  String? get biometricStatusMessage => _biometricStatusMessage;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      _isPinSet = await _securityService.isPinSet();
      _isBiometricEnabled = await _securityService.isBiometricEnabled();
      _isBiometricAvailable = await _securityService.isBiometricAvailable();
      _availableBiometrics = await _securityService.getAvailableBiometrics();
    } catch (e) {
      // Handle error silently
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> refresh() async {
    await initialize();
  }

  Future<bool> authenticateWithBiometrics() async {
    _authenticating = true;
    _biometricStatusMessage = null;
    notifyListeners();

    try {
      final authenticated = await _securityService.authenticateWithBiometrics();
      
      if (authenticated) {
        await _securityService.enableBiometric();
        await refresh();
        return true;
      } else {
        _biometricStatusMessage = 'Authentication failed or was cancelled';
        return false;
      }
    } catch (e) {
      _biometricStatusMessage = 'Error: $e';
      return false;
    } finally {
      _authenticating = false;
      notifyListeners();
    }
  }

  Future<bool> disableBiometric() async {
    try {
      await _securityService.disableBiometric();
      await refresh();
      return true;
    } catch (e) {
      _biometricStatusMessage = 'Error disabling biometric: $e';
      notifyListeners();
      return false;
    }
  }

  void clearBiometricStatusMessage() {
    _biometricStatusMessage = null;
    notifyListeners();
  }
}

