import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationSettingsViewModel extends ChangeNotifier {
  bool _budgetAlerts = true;
  bool _transactionAlerts = true;
  bool _backupAlerts = true;
  bool _weeklyInsights = true;
  bool _monthlyReports = true;
  bool _dailySummary = false;
  bool _isLoading = true;

  bool get budgetAlerts => _budgetAlerts;
  bool get transactionAlerts => _transactionAlerts;
  bool get backupAlerts => _backupAlerts;
  bool get weeklyInsights => _weeklyInsights;
  bool get monthlyReports => _monthlyReports;
  bool get dailySummary => _dailySummary;
  bool get isLoading => _isLoading;

  Future<void> initialize() async {
    _isLoading = true;
    notifyListeners();

    try {
      final prefs = await SharedPreferences.getInstance();
      _budgetAlerts = prefs.getBool('notif_budget_alerts') ?? true;
      _transactionAlerts = prefs.getBool('notif_transaction_alerts') ?? true;
      _backupAlerts = prefs.getBool('notif_backup_alerts') ?? true;
      _weeklyInsights = prefs.getBool('notif_weekly_insights') ?? true;
      _monthlyReports = prefs.getBool('notif_monthly_reports') ?? true;
      _dailySummary = prefs.getBool('notif_daily_summary') ?? false;
    } catch (e) {
      // Handle error silently, use defaults
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateBudgetAlerts(bool value) async {
    _budgetAlerts = value;
    notifyListeners();
    await _saveSetting('notif_budget_alerts', value);
  }

  Future<void> updateTransactionAlerts(bool value) async {
    _transactionAlerts = value;
    notifyListeners();
    await _saveSetting('notif_transaction_alerts', value);
  }

  Future<void> updateDailySummary(bool value) async {
    _dailySummary = value;
    notifyListeners();
    await _saveSetting('notif_daily_summary', value);
  }

  Future<void> updateBackupAlerts(bool value) async {
    _backupAlerts = value;
    notifyListeners();
    await _saveSetting('notif_backup_alerts', value);
  }

  Future<void> updateWeeklyInsights(bool value) async {
    _weeklyInsights = value;
    notifyListeners();
    await _saveSetting('notif_weekly_insights', value);
  }

  Future<void> updateMonthlyReports(bool value) async {
    _monthlyReports = value;
    notifyListeners();
    await _saveSetting('notif_monthly_reports', value);
  }

  Future<void> _saveSetting(String key, bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(key, value);
    } catch (e) {
      // Handle error silently
    }
  }
}

