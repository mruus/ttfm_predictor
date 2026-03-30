import 'package:flutter/foundation.dart';
import 'forex_pair.dart';

/// Calculation model for position size and risk/reward
@immutable
class Calculation {
  final ForexPair pair;
  final double currentPrice;
  final double balance;
  final double riskPercent;
  final double riskAmount;
  final double stopLossPrice;
  final double? takeProfitPrice;
  final double pipValuePerLot;

  const Calculation({
    required this.pair,
    required this.currentPrice,
    required this.balance,
    required this.riskPercent,
    required this.riskAmount,
    required this.stopLossPrice,
    this.takeProfitPrice,
    required this.pipValuePerLot,
  });

  /// Calculate position size in lots
  double get positionSizeLots {
    if (stopLossPrice == currentPrice) return 0.0;

    // Calculate pips between current price and stop loss
    final double pips = (currentPrice - stopLossPrice).abs() / pair.pipValue;

    // Calculate pip value in USD for this pair at current price
    // For USD quote currency, pip value per lot is $10
    // For non-USD quote, we need to convert using current price
    double effectivePipValue = pipValuePerLot;

    // If quote currency is not USD, adjust pip value
    if (pair.quoteCurrency != 'USD') {
      // For JPY pairs, pip is 0.01, so value per lot is 1000 units of quote currency
      // Convert to USD using current price
      final double quoteUnitsPerPip = pair.isJpyPair ? 1000.0 : 10000.0;
      effectivePipValue = quoteUnitsPerPip / currentPrice;
    }

    // Calculate lots: Risk amount / (pips × pip value per lot)
    if (pips == 0 || effectivePipValue == 0) return 0.0;
    return riskAmount / (pips * effectivePipValue);
  }

  /// Get risk amount in dollars (same as input)
  double get riskDollars => riskAmount;

  /// Calculate reward for a given R multiple
  double rewardForR(double rMultiple) {
    final double lots = positionSizeLots;
    if (lots == 0) return 0.0;

    // Calculate pips for this R multiple based on stop loss pips
    final double stopLossPips =
        (currentPrice - stopLossPrice).abs() / pair.pipValue;
    final double targetPips = stopLossPips * rMultiple;

    // Calculate pip value in USD for this pair
    double effectivePipValue = pipValuePerLot;

    if (pair.quoteCurrency != 'USD') {
      final double quoteUnitsPerPip = pair.isJpyPair ? 1000.0 : 10000.0;
      effectivePipValue = quoteUnitsPerPip / currentPrice;
    }

    return lots * targetPips * effectivePipValue;
  }

  /// Get 1R reward (if take profit is set, use it; otherwise calculate from stop loss)
  double get reward1R {
    if (takeProfitPrice != null) {
      // Calculate actual reward from take profit
      final double lots = positionSizeLots;
      if (lots == 0) return 0.0;

      final double pipsToTarget =
          (takeProfitPrice! - currentPrice).abs() / pair.pipValue;

      double effectivePipValue = pipValuePerLot;
      if (pair.quoteCurrency != 'USD') {
        final double quoteUnitsPerPip = pair.isJpyPair ? 1000.0 : 10000.0;
        effectivePipValue = quoteUnitsPerPip / currentPrice;
      }

      return lots * pipsToTarget * effectivePipValue;
    }

    // Default to 1R based on stop loss
    return rewardForR(1.0);
  }

  /// Get R multiple for take profit (if set)
  double? get takeProfitRMultiple {
    if (takeProfitPrice == null) return null;

    final double stopLossPips =
        (currentPrice - stopLossPrice).abs() / pair.pipValue;
    if (stopLossPips == 0) return null;

    final double takeProfitPips =
        (takeProfitPrice! - currentPrice).abs() / pair.pipValue;
    return takeProfitPips / stopLossPips;
  }

  /// Copy with new values
  Calculation copyWith({
    ForexPair? pair,
    double? currentPrice,
    double? balance,
    double? riskPercent,
    double? riskAmount,
    double? stopLossPrice,
    double? takeProfitPrice,
    double? pipValuePerLot,
  }) {
    return Calculation(
      pair: pair ?? this.pair,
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
      other is Calculation &&
          runtimeType == other.runtimeType &&
          pair == other.pair &&
          currentPrice == other.currentPrice &&
          balance == other.balance &&
          riskPercent == other.riskPercent &&
          riskAmount == other.riskAmount &&
          stopLossPrice == other.stopLossPrice &&
          takeProfitPrice == other.takeProfitPrice &&
          pipValuePerLot == other.pipValuePerLot;

  @override
  int get hashCode =>
      pair.hashCode ^
      currentPrice.hashCode ^
      balance.hashCode ^
      riskPercent.hashCode ^
      riskAmount.hashCode ^
      stopLossPrice.hashCode ^
      takeProfitPrice.hashCode ^
      pipValuePerLot.hashCode;

  @override
  String toString() {
    return 'Calculation('
        'pair: $pair, '
        'price: $currentPrice, '
        'balance: \$$balance, '
        'risk: ${riskPercent}% (\$$riskAmount), '
        'SL: $stopLossPrice, '
        'TP: $takeProfitPrice, '
        'lots: ${positionSizeLots.toStringAsFixed(2)})';
  }
}
