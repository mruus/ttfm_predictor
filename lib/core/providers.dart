import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../models/app_state.dart';
import '../models/calculation.dart';
import '../models/forex_pair.dart';
import '../services/forex_api_service.dart';
import '../services/secure_storage_service.dart';

/// Provider for FlutterSecureStorage instance
final flutterSecureStorageProvider = Provider<FlutterSecureStorage>((ref) {
  return const FlutterSecureStorage();
});

/// Provider for HTTP client
final httpClientProvider = Provider<http.Client>((ref) {
  return http.Client();
});

/// Provider for SecureStorageService
final secureStorageServiceProvider = Provider<SecureStorageService>((ref) {
  return SecureStorageService(storage: ref.watch(flutterSecureStorageProvider));
});

/// Provider for ForexApiService (requires API key)
final forexApiServiceProvider = Provider.family<ForexApiService, String?>((
  ref,
  apiKey,
) {
  return ForexApiService(
    apiKey: apiKey ?? '',
    client: ref.watch(httpClientProvider),
  );
});

/// Provider for app settings state
final appSettingsProvider =
    StateNotifierProvider<AppSettingsNotifier, AppSettings>((ref) {
      return AppSettingsNotifier(ref.watch(secureStorageServiceProvider));
    });

/// Notifier for app settings
class AppSettingsNotifier extends StateNotifier<AppSettings> {
  final SecureStorageService _storageService;

  AppSettingsNotifier(this._storageService) : super(AppSettings.defaults) {
    _loadSettings();
  }

  /// Load settings from secure storage
  Future<void> _loadSettings() async {
    try {
      final apiKey = await _storageService.getApiKey();
      final rewardLevels = await _storageService.getRewardLevels();
      final defaultBalance = await _storageService.getDefaultBalance();
      final defaultRiskPercent = await _storageService.getDefaultRiskPercent();

      state = state.copyWith(
        apiKey: apiKey,
        rewardLevels: rewardLevels,
        defaultBalance: defaultBalance,
        defaultRiskPercent: defaultRiskPercent,
      );
    } catch (e) {
      // Keep default settings if loading fails
      // Keep default settings if loading fails
      // print('Error loading settings: $e');
    }
  }

  /// Update API key
  Future<void> updateApiKey(String apiKey) async {
    await _storageService.saveApiKey(apiKey);
    state = state.copyWith(apiKey: apiKey);
  }

  /// Update reward levels
  Future<void> updateRewardLevels(List<double> rewardLevels) async {
    await _storageService.saveRewardLevels(rewardLevels);
    state = state.copyWith(rewardLevels: rewardLevels);
  }

  /// Add a reward level
  Future<void> addRewardLevel(double level) async {
    final newLevels = List<double>.from(state.rewardLevels)..add(level);
    newLevels.sort();
    await updateRewardLevels(newLevels);
  }

  /// Remove a reward level
  Future<void> removeRewardLevel(double level) async {
    final newLevels = List<double>.from(state.rewardLevels)..remove(level);
    await updateRewardLevels(newLevels);
  }

  /// Update default balance
  Future<void> updateDefaultBalance(double balance) async {
    await _storageService.saveDefaultBalance(balance);
    state = state.copyWith(defaultBalance: balance);
  }

  /// Update default risk percent
  Future<void> updateDefaultRiskPercent(double riskPercent) async {
    await _storageService.saveDefaultRiskPercent(riskPercent);
    state = state.copyWith(defaultRiskPercent: riskPercent);
  }

  /// Clear all settings
  Future<void> clearSettings() async {
    await _storageService.clearAll();
    state = AppSettings.defaults;
  }
}

/// Provider for app state (combines settings with current calculation)
final appStateProvider = StateNotifierProvider<AppStateNotifier, AppState>((
  ref,
) {
  return AppStateNotifier(ref);
});

/// Notifier for app state
class AppStateNotifier extends StateNotifier<AppState> {
  AppStateNotifier(Ref ref) : super(AppState.initial()) {
    state = state.copyWith(settings: ref.read(appSettingsProvider));
    ref.listen<AppSettings>(appSettingsProvider, (previous, next) {
      state = state.copyWith(settings: next);
    });
  }

  /// Update selected forex pair
  void updateSelectedPair(ForexPair pair) {
    state = state.copyWith(selectedPair: pair);
  }

  /// Update current price
  void updateCurrentPrice(double price) {
    state = state.copyWith(currentPrice: price);
  }

  /// Update balance
  void updateBalance(double balance) {
    final riskAmount = balance * (state.riskPercent / 100);
    state = state.copyWith(balance: balance, riskAmount: riskAmount);
  }

  /// Update risk percent
  void updateRiskPercent(double percent) {
    final riskAmount = state.balance * (percent / 100);
    state = state.copyWith(riskPercent: percent, riskAmount: riskAmount);
  }

  /// Update risk amount directly
  void updateRiskAmount(double amount) {
    if (state.balance <= 0) {
      state = state.copyWith(riskAmount: amount, riskPercent: 0.0);
      return;
    }
    final percent = (amount / state.balance) * 100;
    state = state.copyWith(riskPercent: percent, riskAmount: amount);
  }

  /// Update stop loss price
  void updateStopLossPrice(double price) {
    state = state.copyWith(stopLossPrice: price);
  }

  /// Update take profit price
  void updateTakeProfitPrice(double? price) {
    state = state.copyWith(takeProfitPrice: price);
  }

  /// Update pip value per lot
  void updatePipValuePerLot(double pipValue) {
    state = state.copyWith(pipValuePerLot: pipValue);
  }

  /// Fetch live price for selected pair
  Future<void> fetchLivePrice() async {
    final apiKey = state.settings.apiKey;
    if (apiKey == null || apiKey.isEmpty) {
      throw Exception('API key not set');
    }

    try {
      final service = ForexApiService(apiKey: apiKey);
      final rate = await service.fetchPairRate(state.selectedPair.symbol);

      // Calculate pip value for this pair
      final pipValue = service.calculatePipValuePerLot(
        pairSymbol: state.selectedPair.symbol,
        currentRate: rate,
      );

      state = state.copyWith(currentPrice: rate, pipValuePerLot: pipValue);
    } catch (e) {
      rethrow;
    }
  }

  /// Reset to default values
  void reset() {
    state = AppState.initial().copyWith(settings: state.settings);
  }
}

/// Provider for current calculation (derived from app state)
final calculationProvider = Provider<Calculation>((ref) {
  final appState = ref.watch(appStateProvider);
  return appState.calculation;
});

/// Provider for reward calculations
final rewardCalculationsProvider = Provider<Map<double, double>>((ref) {
  final calculation = ref.watch(calculationProvider);
  final rewardLevels = ref.watch(
    appSettingsProvider.select((s) => s.rewardLevels),
  );

  final Map<double, double> rewards = {};
  for (final level in rewardLevels) {
    rewards[level] = calculation.rewardForR(level);
  }

  return rewards;
});
