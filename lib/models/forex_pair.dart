import 'package:flutter/foundation.dart';

/// Forex currency pair model
@immutable
class ForexPair {
  final String symbol;
  final String name;
  final String baseCurrency;
  final String quoteCurrency;
  final bool isJpyPair;

  const ForexPair({
    required this.symbol,
    required this.name,
    required this.baseCurrency,
    required this.quoteCurrency,
    required this.isJpyPair,
  });

  /// Get pip value for this pair (0.0001 for non-JPY, 0.01 for JPY pairs)
  double get pipValue => isJpyPair ? 0.01 : 0.0001;

  /// Get display name with symbol
  String get displayName => '$name ($symbol)';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ForexPair &&
          runtimeType == other.runtimeType &&
          symbol == other.symbol;

  @override
  int get hashCode => symbol.hashCode;

  @override
  String toString() => 'ForexPair(symbol: $symbol, name: $name)';

  /// Common forex pairs for the app
  static final List<ForexPair> commonPairs = [
    // Major pairs
    ForexPair(
      symbol: 'EURUSD',
      name: 'Euro/US Dollar',
      baseCurrency: 'EUR',
      quoteCurrency: 'USD',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'GBPUSD',
      name: 'British Pound/US Dollar',
      baseCurrency: 'GBP',
      quoteCurrency: 'USD',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'USDJPY',
      name: 'US Dollar/Japanese Yen',
      baseCurrency: 'USD',
      quoteCurrency: 'JPY',
      isJpyPair: true,
    ),
    ForexPair(
      symbol: 'USDCHF',
      name: 'US Dollar/Swiss Franc',
      baseCurrency: 'USD',
      quoteCurrency: 'CHF',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'AUDUSD',
      name: 'Australian Dollar/US Dollar',
      baseCurrency: 'AUD',
      quoteCurrency: 'USD',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'USDCAD',
      name: 'US Dollar/Canadian Dollar',
      baseCurrency: 'USD',
      quoteCurrency: 'CAD',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'NZDUSD',
      name: 'New Zealand Dollar/US Dollar',
      baseCurrency: 'NZD',
      quoteCurrency: 'USD',
      isJpyPair: false,
    ),
    // GBP pairs (default is GBPJPY)
    ForexPair(
      symbol: 'GBPJPY',
      name: 'British Pound/Japanese Yen',
      baseCurrency: 'GBP',
      quoteCurrency: 'JPY',
      isJpyPair: true,
    ),
    ForexPair(
      symbol: 'GBPCHF',
      name: 'British Pound/Swiss Franc',
      baseCurrency: 'GBP',
      quoteCurrency: 'CHF',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'GBPCAD',
      name: 'British Pound/Canadian Dollar',
      baseCurrency: 'GBP',
      quoteCurrency: 'CAD',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'GBPAUD',
      name: 'British Pound/Australian Dollar',
      baseCurrency: 'GBP',
      quoteCurrency: 'AUD',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'GBPNZD',
      name: 'British Pound/New Zealand Dollar',
      baseCurrency: 'GBP',
      quoteCurrency: 'NZD',
      isJpyPair: false,
    ),
    // EUR pairs
    ForexPair(
      symbol: 'EURGBP',
      name: 'Euro/British Pound',
      baseCurrency: 'EUR',
      quoteCurrency: 'GBP',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'EURJPY',
      name: 'Euro/Japanese Yen',
      baseCurrency: 'EUR',
      quoteCurrency: 'JPY',
      isJpyPair: true,
    ),
    ForexPair(
      symbol: 'EURCHF',
      name: 'Euro/Swiss Franc',
      baseCurrency: 'EUR',
      quoteCurrency: 'CHF',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'EURCAD',
      name: 'Euro/Canadian Dollar',
      baseCurrency: 'EUR',
      quoteCurrency: 'CAD',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'EURAUD',
      name: 'Euro/Australian Dollar',
      baseCurrency: 'EUR',
      quoteCurrency: 'AUD',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'EURNZD',
      name: 'Euro/New Zealand Dollar',
      baseCurrency: 'EUR',
      quoteCurrency: 'NZD',
      isJpyPair: false,
    ),
    // Other JPY pairs
    ForexPair(
      symbol: 'AUDJPY',
      name: 'Australian Dollar/Japanese Yen',
      baseCurrency: 'AUD',
      quoteCurrency: 'JPY',
      isJpyPair: true,
    ),
    ForexPair(
      symbol: 'CADJPY',
      name: 'Canadian Dollar/Japanese Yen',
      baseCurrency: 'CAD',
      quoteCurrency: 'JPY',
      isJpyPair: true,
    ),
    ForexPair(
      symbol: 'CHFJPY',
      name: 'Swiss Franc/Japanese Yen',
      baseCurrency: 'CHF',
      quoteCurrency: 'JPY',
      isJpyPair: true,
    ),
    ForexPair(
      symbol: 'NZDJPY',
      name: 'New Zealand Dollar/Japanese Yen',
      baseCurrency: 'NZD',
      quoteCurrency: 'JPY',
      isJpyPair: true,
    ),
    // Other crosses
    ForexPair(
      symbol: 'AUDCAD',
      name: 'Australian Dollar/Canadian Dollar',
      baseCurrency: 'AUD',
      quoteCurrency: 'CAD',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'AUDCHF',
      name: 'Australian Dollar/Swiss Franc',
      baseCurrency: 'AUD',
      quoteCurrency: 'CHF',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'AUDNZD',
      name: 'Australian Dollar/New Zealand Dollar',
      baseCurrency: 'AUD',
      quoteCurrency: 'NZD',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'CADCHF',
      name: 'Canadian Dollar/Swiss Franc',
      baseCurrency: 'CAD',
      quoteCurrency: 'CHF',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'CHFCAD',
      name: 'Swiss Franc/Canadian Dollar',
      baseCurrency: 'CHF',
      quoteCurrency: 'CAD',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'NZDCAD',
      name: 'New Zealand Dollar/Canadian Dollar',
      baseCurrency: 'NZD',
      quoteCurrency: 'CAD',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'NZDCHF',
      name: 'New Zealand Dollar/Swiss Franc',
      baseCurrency: 'NZD',
      quoteCurrency: 'CHF',
      isJpyPair: false,
    ),
    // Exotic pairs
    ForexPair(
      symbol: 'USDSEK',
      name: 'US Dollar/Swedish Krona',
      baseCurrency: 'USD',
      quoteCurrency: 'SEK',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'USDNOK',
      name: 'US Dollar/Norwegian Krone',
      baseCurrency: 'USD',
      quoteCurrency: 'NOK',
      isJpyPair: false,
    ),
    ForexPair(
      symbol: 'USDDKK',
      name: 'US Dollar/Danish Krone',
      baseCurrency: 'USD',
      quoteCurrency: 'DKK',
      isJpyPair: false,
    ),
  ];

  /// Find a forex pair by symbol
  static ForexPair? findBySymbol(String symbol) {
    return commonPairs.firstWhere(
      (pair) => pair.symbol == symbol.toUpperCase(),
      orElse: () => ForexPair(
        symbol: symbol.toUpperCase(),
        name: symbol.toUpperCase(),
        baseCurrency: symbol.substring(0, 3),
        quoteCurrency: symbol.substring(3),
        isJpyPair: symbol.toUpperCase().contains('JPY'),
      ),
    );
  }

  /// Default pair (GBPJPY)
  static ForexPair get defaultPair => findBySymbol('GBPJPY')!;
}
