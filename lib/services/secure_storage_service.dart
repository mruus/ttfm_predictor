import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../models/app_state.dart';

/// Secure storage service for sensitive data like API keys
class SecureStorageService {
  static const String _apiKeyKey = 'forex_rate_api_key';
  static const String _rewardLevelsKey = 'reward_levels';
  static const String _defaultBalanceKey = 'default_balance';
  static const String _defaultRiskPercentKey = 'default_risk_percent';

  final FlutterSecureStorage _storage;

  /// Create a new secure storage service
  SecureStorageService({FlutterSecureStorage? storage})
    : _storage = storage ?? const FlutterSecureStorage();

  /// Save API key securely
  Future<void> saveApiKey(String apiKey) async {
    await _storage.write(key: _apiKeyKey, value: apiKey);
  }

  /// Get API key from secure storage
  Future<String?> getApiKey() async {
    return await _storage.read(key: _apiKeyKey);
  }

  /// Delete API key from secure storage
  Future<void> deleteApiKey() async {
    await _storage.delete(key: _apiKeyKey);
  }

  /// Save reward levels as comma-separated string
  Future<void> saveRewardLevels(List<double> levels) async {
    final String levelsString = levels.map((e) => e.toString()).join(',');
    await _storage.write(key: _rewardLevelsKey, value: levelsString);
  }

  /// Get reward levels from secure storage
  Future<List<double>> getRewardLevels() async {
    final String? levelsString = await _storage.read(key: _rewardLevelsKey);
    if (levelsString == null || levelsString.isEmpty) {
      return AppSettings.defaultRewardLevels;
    }

    try {
      return levelsString
          .split(',')
          .map((e) => double.tryParse(e.trim()) ?? 0.0)
          .where((e) => e > 0)
          .toList();
    } catch (e) {
      return AppSettings.defaultRewardLevels;
    }
  }

  /// Save default balance
  Future<void> saveDefaultBalance(double balance) async {
    await _storage.write(key: _defaultBalanceKey, value: balance.toString());
  }

  /// Get default balance from secure storage
  Future<double> getDefaultBalance() async {
    final String? balanceString = await _storage.read(key: _defaultBalanceKey);
    if (balanceString == null || balanceString.isEmpty) {
      return AppSettings.defaults.defaultBalance;
    }

    try {
      return double.tryParse(balanceString) ??
          AppSettings.defaults.defaultBalance;
    } catch (e) {
      return AppSettings.defaults.defaultBalance;
    }
  }

  /// Save default risk percent
  Future<void> saveDefaultRiskPercent(double riskPercent) async {
    await _storage.write(
      key: _defaultRiskPercentKey,
      value: riskPercent.toString(),
    );
  }

  /// Get default risk percent from secure storage
  Future<double> getDefaultRiskPercent() async {
    final String? riskPercentString = await _storage.read(
      key: _defaultRiskPercentKey,
    );
    if (riskPercentString == null || riskPercentString.isEmpty) {
      return AppSettings.defaults.defaultRiskPercent;
    }

    try {
      return double.tryParse(riskPercentString) ??
          AppSettings.defaults.defaultRiskPercent;
    } catch (e) {
      return AppSettings.defaults.defaultRiskPercent;
    }
  }

  /// Clear all stored data
  Future<void> clearAll() async {
    await _storage.deleteAll();
  }
}
