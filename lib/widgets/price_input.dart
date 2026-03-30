import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ttfm_predictor/core/app_theme.dart';
import 'package:ttfm_predictor/core/providers.dart';

/// Price input widget with live price fetch button
class PriceInput extends ConsumerStatefulWidget {
  const PriceInput({super.key});

  @override
  ConsumerState<PriceInput> createState() => _PriceInputState();
}

class _PriceInputState extends ConsumerState<PriceInput> {
  final TextEditingController _priceController = TextEditingController();
  bool _syncingPrice = false;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _priceController.addListener(_onPriceChanged);
  }

  @override
  void dispose() {
    _priceController.dispose();
    super.dispose();
  }

  void _onPriceChanged() {
    if (_syncingPrice) return;
    final text = _priceController.text.trim();
    if (text.isEmpty) {
      ref.read(appStateProvider.notifier).updateCurrentPrice(0);
      setState(() => _errorMessage = null);
      return;
    }
    final price = double.tryParse(text);
    if (price != null && price > 0) {
      ref.read(appStateProvider.notifier).updateCurrentPrice(price);
      setState(() => _errorMessage = null);
    }
  }

  Future<void> _fetchLivePrice() async {
    final settings = ref.read(appSettingsProvider);
    if (!settings.hasApiKey) {
      setState(() {
        _errorMessage = 'API key not set. Please add it in Settings.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await ref.read(appStateProvider.notifier).fetchLivePrice();
      final currentPrice = ref.read(appStateProvider).currentPrice;
      _syncingPrice = true;
      _priceController.text = currentPrice.toStringAsFixed(5);
      _syncingPrice = false;
      setState(() {
        _errorMessage = null;
      });
    } catch (e) {
      setState(() {
        _errorMessage = 'Failed to fetch price: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentPrice = ref.watch(
      appStateProvider.select((state) => state.currentPrice),
    );
    final selectedPair = ref.watch(
      appStateProvider.select((state) => state.selectedPair),
    );

    // Update controller if price changed externally
    if (currentPrice > 0 &&
        _priceController.text.isNotEmpty &&
        double.tryParse(_priceController.text) != currentPrice) {
      _syncingPrice = true;
      _priceController.text = currentPrice.toStringAsFixed(5);
      _syncingPrice = false;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Current Price',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: AppTheme.primaryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(4),
                border: Border.all(
                  color: AppTheme.primaryColor.withOpacity(0.3),
                ),
              ),
              child: Text(
                selectedPair.symbol,
                style: TextStyle(
                  color: AppTheme.primaryColor,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  controller: _priceController,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) {
                    FocusScope.of(context).unfocus();
                  },
                  decoration: InputDecoration(
                    hintText: 'Enter price...',
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 14,
                    ),
                    prefixIcon: const Icon(Icons.attach_money, size: 20),
                    errorText: _errorMessage,
                    errorStyle: const TextStyle(
                      color: AppTheme.errorColor,
                      fontSize: 12,
                    ),
                  ),
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 120,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _fetchLivePrice,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                            Colors.white,
                          ),
                        ),
                      )
                    : const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.refresh, size: 18),
                          SizedBox(width: 6),
                          Text('Live Price'),
                        ],
                      ),
              ),
            ),
          ],
        ),
        if (_errorMessage != null) ...[
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.errorColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppTheme.errorColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(Icons.error_outline, color: AppTheme.errorColor, size: 16),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _errorMessage!,
                    style: TextStyle(color: AppTheme.errorColor, fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ],
        const SizedBox(height: 4),
        Text(
          'Enter price manually or fetch live price with API',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.textSecondaryColor,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
