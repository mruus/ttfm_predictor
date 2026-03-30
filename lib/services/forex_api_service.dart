import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';

/// Forex API service for fetching live rates from ForexRateAPI.com
class ForexApiService {
  static const String _baseUrl = 'https://api.forexrateapi.com/v1';
  static const String _latestEndpoint = '/latest';

  final String apiKey;
  final http.Client client;

  /// Create a new Forex API service
  ForexApiService({required this.apiKey, http.Client? client})
    : client = client ?? http.Client();

  /// Fetch latest rates for multiple currencies
  Future<Map<String, double>> fetchLatestRates({
    required String baseCurrency,
    List<String>? symbols,
  }) async {
    try {
      final Map<String, String> queryParams = {
        'api_key': apiKey,
        'base': baseCurrency,
      };

      if (symbols != null && symbols.isNotEmpty) {
        queryParams['symbols'] = symbols.join(',');
      }

      final Uri uri = Uri.parse(
        '$_baseUrl$_latestEndpoint',
      ).replace(queryParameters: queryParams);

      final response = await client
          .get(uri, headers: {'Accept': 'application/json'})
          .timeout(const Duration(seconds: 10));

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);

        if (data['success'] == true) {
          final Map<String, dynamic> rates = data['rates'];
          final Map<String, double> result = {};

          for (final entry in rates.entries) {
            result[entry.key] = entry.value.toDouble();
          }

          return result;
        } else {
          throw Exception('API returned error: ${data['error']}');
        }
      } else if (response.statusCode == 401) {
        throw Exception('Invalid API key');
      } else if (response.statusCode == 429) {
        throw Exception('Rate limit exceeded');
      } else {
        throw Exception('Failed to fetch rates: ${response.statusCode}');
      }
    } catch (e) {
      if (e is http.ClientException) {
        throw Exception('Network error: ${e.message}');
      }
      rethrow;
    }
  }

  /// Fetch rate for a specific forex pair
  Future<double> fetchPairRate(String pairSymbol) async {
    // Extract base and quote currencies from pair symbol (e.g., "EURUSD" -> "EUR", "USD")
    if (pairSymbol.length != 6) {
      throw Exception('Invalid pair symbol: $pairSymbol');
    }

    final String baseCurrency = pairSymbol.substring(0, 3);
    final String quoteCurrency = pairSymbol.substring(3);

    try {
      final rates = await fetchLatestRates(
        baseCurrency: baseCurrency,
        symbols: [quoteCurrency],
      );

      if (rates.containsKey(quoteCurrency)) {
        return rates[quoteCurrency]!;
      } else {
        throw Exception('Rate not found for $pairSymbol');
      }
    } catch (e) {
      // For development/testing, return a mock rate if API fails
      if (apiKey.isEmpty || apiKey == 'your_api_key_here') {
        debugPrint('Using mock rate for $pairSymbol (no valid API key)');
        return _getMockRate(pairSymbol);
      }
      rethrow;
    }
  }

  /// Get mock rate for development/testing
  double _getMockRate(String pairSymbol) {
    final Map<String, double> mockRates = {
      'EURUSD': 1.0850,
      'GBPUSD': 1.2650,
      'USDJPY': 151.50,
      'USDCHF': 0.9050,
      'AUDUSD': 0.6550,
      'USDCAD': 1.3550,
      'NZDUSD': 0.6050,
      'GBPJPY': 191.50,
      'GBPCHF': 1.1450,
      'GBPCAD': 1.7150,
      'GBPAUD': 1.9300,
      'GBPNZD': 2.0900,
      'EURGBP': 0.8575,
      'EURJPY': 164.50,
      'EURCHF': 0.9825,
      'EURCAD': 1.4750,
      'EURAUD': 1.6600,
      'EURNZD': 1.7950,
      'AUDJPY': 99.25,
      'CADJPY': 111.75,
      'CHFJPY': 167.50,
      'NZDJPY': 91.75,
      'AUDCAD': 0.8875,
      'AUDCHF': 0.5925,
      'AUDNZD': 1.0825,
      'CADCHF': 0.6675,
      'CHFCAD': 1.4975,
      'NZDCAD': 0.8200,
      'NZDCHF': 0.5475,
      'USDSEK': 10.5250,
      'USDNOK': 10.7250,
      'USDDKK': 6.9250,
    };

    return mockRates[pairSymbol] ?? 1.0;
  }

  /// Check if API key is valid by making a test request
  Future<bool> validateApiKey() async {
    try {
      await fetchLatestRates(baseCurrency: 'USD', symbols: ['EUR']);
      return true;
    } catch (e) {
      debugPrint('API key validation failed: $e');
      return false;
    }
  }

  /// Calculate pip value for a pair at current rate
  /// Returns pip value in USD per standard lot (100,000 units)
  double calculatePipValuePerLot({
    required String pairSymbol,
    required double currentRate,
  }) {
    // Extract quote currency
    final String quoteCurrency = pairSymbol.substring(3);

    // For USD quote currency, pip value per lot is $10
    if (quoteCurrency == 'USD') {
      return 10.0;
    }

    // For JPY pairs, pip is 0.01 (1% of 0.0001)
    final bool isJpyPair = pairSymbol.contains('JPY');

    // For non-USD quote currencies, we need to convert
    // Standard lot = 100,000 units of base currency
    // Pip value in quote currency = 100,000 × pip size
    // Then convert to USD using current rate

    final double pipSize = isJpyPair ? 0.01 : 0.0001;
    final double pipValueInQuoteCurrency = 100000 * pipSize;

    // Convert to USD
    // If quote is EUR and we want USD value: pipValueInEUR / (EURUSD rate)
    // But we have rate as base/quote, so we need inverse for conversion
    // Example: For GBPJPY, rate is GBP/JPY, we need JPY/USD or USD/JPY

    // For now, return a reasonable estimate
    // In production, you would need to fetch USD/quote rate
    return 10.0; // Default estimate
  }

  /// Dispose of HTTP client resources
  void dispose() {
    client.close();
  }
}
