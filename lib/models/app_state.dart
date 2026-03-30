import 'package:flutter/foundation.dart';
import 'forex_pair.dart';
import 'calculation.dart';

/// App settings model
@immutable
class AppSettings {
  final String? apiKey;
  final List<double> rewardLevels;
  final double defaultBalance;
  final double defaultRiskPercent;

  const AppSettings({
    this.apiKey,
    required this.rewardLevels,
    this.defaultBalance = 10000.0,
    this.defaultRiskPercent = 1.0,
  });

  /// Default reward levels: 0.5, 1.0, 1.5, 2.0, 2.5, 3.0
  static const List<double> defaultRewardLevels = [
    0.5,
    1.0,
    1.5,
    2.0,
    2.5,
    3.0,
  ];

  /// Default settings
  static const AppSettings defaults = AppSettings(
    apiKey: null,
    rewardLevels: defaultRewardLevels,
    defaultBalance: 10000.0,
    defaultRiskPercent: 1.0,
  );

  /// Copy with new values
  AppSettings copyWith({
    String? apiKey,
    List<double>? rewardLevels,
    double? defaultBalance,
    double? defaultRiskPercent,
  }) {
    return AppSettings(
      apiKey: apiKey ?? this.apiKey,
      rewardLevels: rewardLevels ?? this.rewardLevels,
      defaultBalance: defaultBalance ?? this.defaultBalance,
      defaultRiskPercent: defaultRiskPercent ?? this.defaultRiskPercent,
    );
  }

  /// Check if API key is set
  bool get hasApiKey => apiKey != null && apiKey!.isNotEmpty;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettings &&
          runtimeType == other.runtimeType &&
          apiKey == other.apiKey &&
          listEquals(rewardLevels, other.rewardLevels) &&
          defaultBalance == other.defaultBalance &&
          defaultRiskPercent == other.defaultRiskPercent;

  @override
  int get hashCode =>
      apiKey.hashCode ^
      rewardLevels.hashCode ^
      defaultBalance.hashCode ^
      defaultRiskPercent.hashCode;

  @override
  String toString() {
    return 'AppSettings('
        'apiKey: ${apiKey != null ? '***' : 'null'}, '
        'rewardLevels: $rewardLevels, '
        'defaultBalance: \$$defaultBalance, '
        'defaultRiskPercent: ${defaultRiskPercent}%)';
  }
}

/// App state model combining settings and current calculation
@immutable
class AppState {
  final AppSettings settings;
  final ForexPair selectedPair;
  final double currentPrice;
  final double balance;
  final double riskPercent;
  final double riskAmount;
  final double stopLossPrice;
  final double? takeProfitPrice;
  final double pipValuePerLot;

  const AppState({
    required this.settings,
    required this.selectedPair,
    required this.currentPrice,
    required this.balance,
    required this.riskPercent,
    required this.riskAmount,
    required this.stopLossPrice,
    this.takeProfitPrice,
    required this.pipValuePerLot,
  });

  /// Default initial state
  static AppState initial() {
    return AppState(
      settings: AppSettings.defaults,
      selectedPair: ForexPair.defaultPair,
      currentPrice: 0.0,
      balance: AppSettings.defaults.defaultBalance,
      riskPercent: AppSettings.defaults.defaultRiskPercent,
      riskAmount:
          AppSettings.defaults.defaultBalance *
          (AppSettings.defaults.defaultRiskPercent / 100),
      stopLossPrice: 0.0,
      takeProfitPrice: null,
      pipValuePerLot: 10.0, // Default pip value for USD pairs
    );
  }

  /// Create calculation from current state
  Calculation get calculation => Calculation(
    pair: selectedPair,
    currentPrice: currentPrice,
    balance: balance,
    riskPercent: riskPercent,
    riskAmount: riskAmount,
    stopLossPrice: stopLossPrice,
    takeProfitPrice: takeProfitPrice,
    pipValuePerLot: pipValuePerLot,
  );

  /// Copy with new values
  AppState copyWith({
    AppSettings? settings,
    ForexPair? selectedPair,
    double? currentPrice,
    double? balance,
    double? riskPercent,
    double? riskAmount,
    double? stopLossPrice,
    double? takeProfitPrice,
    double? pipValuePerLot,
  }) {
    return AppState(
      settings: settings ?? this.settings,
      selectedPair: selectedPair ?? this.selectedPair,
      currentPrice: currentPrice ?? this.currentPrice,
      balance: balance ?? this.balance,
      riskPercent: riskPercent ?? this.riskPercent,
      riskAmount: riskAmount ?? this.riskAmount,
      stopLossPrice: stopLossPrice ?? this.stopLossPrice,
      takeProfitPrice: takeProfitPrice ?? this.takeProfitPrice,
      pipValuePerLot: pipValuePerLot ?? this.pipValuePerLot,
    );
  }

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppState &&
          runtimeType == other.runtimeType &&
          settings == other.settings &&
          selectedPair == other.selectedPair &&
          currentPrice == other.currentPrice &&
          balance == other.balance &&
          riskPercent == other.riskPercent &&
          riskAmount == other.riskAmount &&
          stopLossPrice == other.stopLossPrice &&
          takeProfitPrice == other.takeProfitPrice &&
          pipValuePerLot == other.pipValuePerLot;

  @override
  int get hashCode =>
      settings.hashCode ^
      selectedPair.hashCode ^
      currentPrice.hashCode ^
      balance.hashCode ^
      riskPercent.hashCode ^
      riskAmount.hashCode ^
      stopLossPrice.hashCode ^
      takeProfitPrice.hashCode ^
      pipValuePerLot.hashCode;

  @override
  String toString() {
    return 'AppState('
        'settings: $settings, '
        'pair: $selectedPair, '
        'price: $currentPrice, '
        'balance: \$$balance, '
        'risk: ${riskPercent}% (\$$riskAmount), '
        'SL: $stopLossPrice, '
        'TP: $takeProfitPrice)';
  }
}
