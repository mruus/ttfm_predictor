import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ttfm_predictor/core/app_theme.dart';
import 'package:ttfm_predictor/core/providers.dart';

/// Stop loss and take profit input widget
class StopLossTakeProfitInput extends ConsumerStatefulWidget {
  const StopLossTakeProfitInput({super.key});

  @override
  ConsumerState<StopLossTakeProfitInput> createState() =>
      _StopLossTakeProfitInputState();
}

class _StopLossTakeProfitInputState
    extends ConsumerState<StopLossTakeProfitInput> {
  final TextEditingController _stopLossController = TextEditingController();
  final TextEditingController _takeProfitController = TextEditingController();
  final FocusNode _stopLossFocus = FocusNode();
  final FocusNode _takeProfitFocus = FocusNode();
  bool _stopLossSync = false;
  bool _takeProfitSync = false;

  @override
  void initState() {
    super.initState();
    _stopLossController.addListener(_onStopLossChanged);
    _takeProfitController.addListener(_onTakeProfitChanged);
    _initializeValues();
  }

  @override
  void dispose() {
    _stopLossController.dispose();
    _takeProfitController.dispose();
    _stopLossFocus.dispose();
    _takeProfitFocus.dispose();
    super.dispose();
  }

  void _initializeValues() {
    final appState = ref.read(appStateProvider);
    if (appState.stopLossPrice > 0) {
      _stopLossSync = true;
      _stopLossController.text = appState.stopLossPrice.toStringAsFixed(5);
      _stopLossSync = false;
    }
    if (appState.takeProfitPrice != null) {
      _takeProfitSync = true;
      _takeProfitController.text = appState.takeProfitPrice!.toStringAsFixed(5);
      _takeProfitSync = false;
    }
  }

  void _onStopLossChanged() {
    if (_stopLossSync) return;
    final text = _stopLossController.text.trim();
    if (text.isEmpty) {
      ref.read(appStateProvider.notifier).updateStopLossPrice(0);
      return;
    }
    final stopLoss = double.tryParse(text);
    if (stopLoss != null && stopLoss > 0) {
      ref.read(appStateProvider.notifier).updateStopLossPrice(stopLoss);
    }
  }

  void _onTakeProfitChanged() {
    if (_takeProfitSync) return;
    final text = _takeProfitController.text.trim();
    if (text.isEmpty) {
      ref.read(appStateProvider.notifier).updateTakeProfitPrice(null);
      return;
    }
    final takeProfit = double.tryParse(text);
    if (takeProfit != null && takeProfit > 0) {
      ref.read(appStateProvider.notifier).updateTakeProfitPrice(takeProfit);
    }
  }

  void _clearTakeProfit() {
    _takeProfitSync = true;
    _takeProfitController.clear();
    _takeProfitSync = false;
    ref.read(appStateProvider.notifier).updateTakeProfitPrice(null);
  }

  @override
  Widget build(BuildContext context) {
    final currentPrice = ref.watch(
      appStateProvider.select((state) => state.currentPrice),
    );
    final stopLossPrice = ref.watch(
      appStateProvider.select((state) => state.stopLossPrice),
    );
    final takeProfitPrice = ref.watch(
      appStateProvider.select((state) => state.takeProfitPrice),
    );
    final selectedPair = ref.watch(
      appStateProvider.select((state) => state.selectedPair),
    );

    // Update controllers if values changed externally
    if (stopLossPrice > 0 &&
        stopLossPrice.toStringAsFixed(5) != _stopLossController.text &&
        !_stopLossFocus.hasFocus) {
      _stopLossSync = true;
      _stopLossController.text = stopLossPrice.toStringAsFixed(5);
      _stopLossSync = false;
    }

    if (takeProfitPrice != null &&
        takeProfitPrice.toStringAsFixed(5) != _takeProfitController.text &&
        !_takeProfitFocus.hasFocus) {
      _takeProfitSync = true;
      _takeProfitController.text = takeProfitPrice.toStringAsFixed(5);
      _takeProfitSync = false;
    }

    // Calculate pips
    double stopLossPips = 0;
    double takeProfitPips = 0;
    if (currentPrice > 0 && stopLossPrice > 0) {
      stopLossPips =
          (currentPrice - stopLossPrice).abs() / selectedPair.pipValue;
    }
    if (currentPrice > 0 && takeProfitPrice != null) {
      takeProfitPips =
          (takeProfitPrice - currentPrice).abs() / selectedPair.pipValue;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Stop Loss & Take Profit',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),

        // Current Price Reference
        if (currentPrice > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.info_outline,
                  color: AppTheme.primaryColor,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Current: ${currentPrice.toStringAsFixed(5)}',
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),

        // Stop Loss Input
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Stop Loss',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.errorColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: AppTheme.errorColor.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    'RISK',
                    style: TextStyle(
                      color: AppTheme.errorColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: TextField(
                controller: _stopLossController,
                focusNode: _stopLossFocus,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => FocusScope.of(context).unfocus(),
                onEditingComplete: () => FocusScope.of(context).unfocus(),
                decoration: InputDecoration(
                  hintText: 'Enter stop loss price...',
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  prefixIcon: Icon(
                    Icons.trending_down,
                    color: AppTheme.errorColor,
                    size: 20,
                  ),
                  suffixIcon: stopLossPips > 0
                      ? Container(
                          padding: const EdgeInsets.only(right: 16),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '${stopLossPips.toStringAsFixed(1)} pips',
                                style: TextStyle(
                                  color: AppTheme.textSecondaryColor,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        )
                      : null,
                ),
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Take Profit Input
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Take Profit (Optional)',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.successColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: AppTheme.successColor.withOpacity(0.3),
                    ),
                  ),
                  child: Text(
                    'REWARD',
                    style: TextStyle(
                      color: AppTheme.successColor,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Container(
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _takeProfitController,
                      focusNode: _takeProfitFocus,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) => FocusScope.of(context).unfocus(),
                      onEditingComplete: () =>
                          FocusScope.of(context).unfocus(),
                      decoration: InputDecoration(
                        hintText: 'Enter take profit price...',
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        prefixIcon: Icon(
                          Icons.trending_up,
                          color: AppTheme.successColor,
                          size: 20,
                        ),
                        suffixIcon: takeProfitPips > 0
                            ? Container(
                                padding: const EdgeInsets.only(right: 16),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      '${takeProfitPips.toStringAsFixed(1)} pips',
                                      style: TextStyle(
                                        color: AppTheme.textSecondaryColor,
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : null,
                      ),
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                  ),
                  if (_takeProfitController.text.isNotEmpty)
                    IconButton(
                      onPressed: _clearTakeProfit,
                      icon: Icon(
                        Icons.clear,
                        color: AppTheme.textSecondaryColor,
                        size: 20,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),

        // R Multiple Info
        if (takeProfitPrice != null && stopLossPips > 0)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.primaryColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: AppTheme.primaryColor.withOpacity(0.3)),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.compare_arrows,
                  color: AppTheme.primaryColor,
                  size: 16,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'TP is ${(takeProfitPips / stopLossPips).toStringAsFixed(2)}R from SL',
                    style: TextStyle(
                      color: AppTheme.primaryColor,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 4),

        Text(
          'Enter SL price (required) and optional TP price',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.textSecondaryColor,
            fontSize: 12,
          ),
        ),
      ],
    );
  }
}
