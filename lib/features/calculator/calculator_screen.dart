import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ttfm_predictor/core/app_theme.dart';
import 'package:ttfm_predictor/core/providers.dart';
import 'package:ttfm_predictor/widgets/pair_selector.dart';
import 'package:ttfm_predictor/widgets/price_input.dart';
import 'package:ttfm_predictor/widgets/balance_risk_input.dart';
import 'package:ttfm_predictor/widgets/stop_loss_take_profit.dart';
import 'package:ttfm_predictor/widgets/results_display.dart';

/// Main calculator screen for TTFM Predictor
class CalculatorScreen extends ConsumerStatefulWidget {
  const CalculatorScreen({super.key});

  @override
  ConsumerState<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends ConsumerState<CalculatorScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _resetToDefaults() async {
    setState(() {
      _isLoading = true;
    });

    try {
      ref.read(appStateProvider.notifier).reset();

      // Show success message
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Reset to default values'),
            backgroundColor: AppTheme.primaryColor,
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                border: Border(
                  bottom: BorderSide(
                    color: AppTheme.cardColor.withAlpha(127),
                    width: 1,
                  ),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TTFM Predictor',
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(
                              color: AppTheme.primaryColor,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                      Text(
                        'Risk-first Forex Calculator',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppTheme.textSecondaryColor,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    onPressed: _isLoading ? null : _resetToDefaults,
                    icon: _isLoading
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                AppTheme.primaryColor,
                              ),
                            ),
                          )
                        : const Icon(Icons.restart_alt),
                    tooltip: 'Reset to defaults',
                  ),
                ],
              ),
            ),

            // Main Content
            Expanded(
              child: GestureDetector(
                onTap: () {
                  FocusScope.of(context).unfocus();
                },
                behavior: HitTestBehavior.opaque,
                child: Scrollbar(
                  controller: _scrollController,
                  child: SingleChildScrollView(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Currency Pair Selection
                        Container(
                          decoration: AppTheme.cardDecoration,
                          padding: const EdgeInsets.all(16),
                          child: const PairSelector(),
                        ),
                        const SizedBox(height: 16),

                        // Current Price Input
                        Container(
                          decoration: AppTheme.cardDecoration,
                          padding: const EdgeInsets.all(16),
                          child: const PriceInput(),
                        ),
                        const SizedBox(height: 16),

                        // Balance and Risk Input
                        Container(
                          decoration: AppTheme.cardDecoration,
                          padding: const EdgeInsets.all(16),
                          child: const BalanceRiskInput(),
                        ),
                        const SizedBox(height: 16),

                        // Stop Loss and Take Profit
                        Container(
                          decoration: AppTheme.cardDecoration,
                          padding: const EdgeInsets.all(16),
                          child: const StopLossTakeProfitInput(),
                        ),
                        const SizedBox(height: 16),

                        // Results Display
                        const ResultsDisplay(),
                        const SizedBox(height: 32),

                        // Info Section
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceColor,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.primaryColor.withAlpha(127),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    Icons.info_outline,
                                    color: AppTheme.primaryColor,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    'How It Works',
                                    style: Theme.of(context)
                                        .textTheme
                                        .headlineSmall
                                        ?.copyWith(
                                          color: AppTheme.primaryColor,
                                        ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              _buildInfoItem(
                                context,
                                'Position Size Formula',
                                'Lots = Risk\$ / (SL pips × pip value per lot)',
                              ),
                              const SizedBox(height: 8),
                              _buildInfoItem(
                                context,
                                'Pip Value',
                                'Non-JPY pairs: 0.0001, JPY pairs: 0.01',
                              ),
                              const SizedBox(height: 8),
                              _buildInfoItem(
                                context,
                                'Risk Calculation',
                                'Risk\$ = Balance × Risk% / 100',
                              ),
                              const SizedBox(height: 8),
                              _buildInfoItem(
                                context,
                                'Reward Calculation',
                                'Reward\$ = Lots × pips_to_target × pip_value',
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoItem(
    BuildContext context,
    String title,
    String description,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.cardColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondaryColor,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
