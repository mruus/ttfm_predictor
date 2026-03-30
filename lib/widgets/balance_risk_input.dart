import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ttfm_predictor/core/app_theme.dart';
import 'package:ttfm_predictor/core/providers.dart';

/// Balance and risk input widget with quick risk buttons
class BalanceRiskInput extends ConsumerStatefulWidget {
  const BalanceRiskInput({super.key});

  @override
  ConsumerState<BalanceRiskInput> createState() => _BalanceRiskInputState();
}

class _BalanceRiskInputState extends ConsumerState<BalanceRiskInput> {
  final TextEditingController _balanceController = TextEditingController();
  final TextEditingController _riskAmountController = TextEditingController();
  final TextEditingController _riskPercentController = TextEditingController();
  final FocusNode _riskPercentFocus = FocusNode();
  final FocusNode _riskAmountFocus = FocusNode();
  bool _balanceSync = false;
  bool _riskPctSync = false;
  bool _riskAmtSync = false;

  @override
  void initState() {
    super.initState();
    _balanceController.addListener(_onBalanceChanged);
    _riskAmountController.addListener(_onRiskAmountChanged);
    _riskPercentController.addListener(_onRiskPercentChanged);
    _initializeValues();
  }

  @override
  void dispose() {
    _balanceController.dispose();
    _riskAmountController.dispose();
    _riskPercentController.dispose();
    _riskPercentFocus.dispose();
    _riskAmountFocus.dispose();
    super.dispose();
  }

  void _initializeValues() {
    final appState = ref.read(appStateProvider);
    _balanceSync = true;
    _balanceController.text = appState.balance.toStringAsFixed(2);
    _balanceSync = false;
    _riskAmtSync = true;
    _riskAmountController.text = appState.riskAmount.toStringAsFixed(2);
    _riskAmtSync = false;
    _riskPctSync = true;
    _riskPercentController.text = appState.riskPercent.toStringAsFixed(1);
    _riskPctSync = false;
  }

  void _onBalanceChanged() {
    if (_balanceSync) return;
    final text = _balanceController.text.trim();
    if (text.isEmpty) {
      ref.read(appStateProvider.notifier).updateBalance(0);
      return;
    }
    final balance = double.tryParse(text);
    if (balance == null) return;
    ref.read(appStateProvider.notifier).updateBalance(balance);
    if (!_riskAmountFocus.hasFocus) {
      final riskPercent = ref.read(appStateProvider).riskPercent;
      final riskAmount = balance * (riskPercent / 100);
      _riskAmtSync = true;
      _riskAmountController.text = riskAmount.toStringAsFixed(2);
      _riskAmtSync = false;
    }
  }

  void _onRiskAmountChanged() {
    if (_riskAmtSync) return;
    final text = _riskAmountController.text.trim();
    if (text.isEmpty) return;
    final riskAmount = double.tryParse(text);
    if (riskAmount == null || riskAmount < 0) return;
    ref.read(appStateProvider.notifier).updateRiskAmount(riskAmount);
    final balance = ref.read(appStateProvider).balance;
    if (balance > 0 && !_riskPercentFocus.hasFocus) {
      final riskPercent = (riskAmount / balance) * 100;
      _riskPctSync = true;
      _riskPercentController.text = riskPercent.toStringAsFixed(1);
      _riskPctSync = false;
    }
  }

  void _onRiskPercentChanged() {
    if (_riskPctSync) return;
    final text = _riskPercentController.text.trim();
    if (text.isEmpty) return;
    final riskPercent = double.tryParse(text);
    if (riskPercent == null || riskPercent < 0) return;
    ref.read(appStateProvider.notifier).updateRiskPercent(riskPercent);
    final balance = ref.read(appStateProvider).balance;
    if (!_riskAmountFocus.hasFocus) {
      final riskAmount = balance * (riskPercent / 100);
      _riskAmtSync = true;
      _riskAmountController.text = riskAmount.toStringAsFixed(2);
      _riskAmtSync = false;
    }
  }

  void _setQuickRisk(double percent) {
    ref.read(appStateProvider.notifier).updateRiskPercent(percent);

    final balance = ref.read(appStateProvider).balance;
    final riskAmount = balance * (percent / 100);

    _riskPctSync = true;
    _riskPercentController.text = percent.toStringAsFixed(1);
    _riskPctSync = false;
    _riskAmtSync = true;
    _riskAmountController.text = riskAmount.toStringAsFixed(2);
    _riskAmtSync = false;
  }

  @override
  Widget build(BuildContext context) {
    final balance = ref.watch(
      appStateProvider.select((state) => state.balance),
    );
    final riskPercent = ref.watch(
      appStateProvider.select((state) => state.riskPercent),
    );
    final riskAmount = ref.watch(
      appStateProvider.select((state) => state.riskAmount),
    );

    // Update controllers if values changed externally
    if (balance.toStringAsFixed(2) != _balanceController.text &&
        _balanceController.text.isNotEmpty) {
      _balanceSync = true;
      _balanceController.text = balance.toStringAsFixed(2);
      _balanceSync = false;
    }

    if (riskPercent.toStringAsFixed(1) != _riskPercentController.text &&
        !_riskPercentFocus.hasFocus) {
      _riskPctSync = true;
      _riskPercentController.text = riskPercent.toStringAsFixed(1);
      _riskPctSync = false;
    }

    if (riskAmount.toStringAsFixed(2) != _riskAmountController.text &&
        !_riskAmountFocus.hasFocus) {
      _riskAmtSync = true;
      _riskAmountController.text = riskAmount.toStringAsFixed(2);
      _riskAmtSync = false;
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Balance Input
        Text(
          'Account Balance (USD)',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: 8),
        Container(
          decoration: BoxDecoration(
            color: Theme.of(context).cardColor,
            borderRadius: BorderRadius.circular(8),
          ),
          child: TextField(
            controller: _balanceController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) {
              FocusScope.of(context).unfocus();
            },
            decoration: InputDecoration(
              hintText: 'Enter balance...',
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 14,
              ),
              prefixIcon: const Icon(Icons.account_balance_wallet, size: 20),
              suffixText: 'USD',
              suffixStyle: TextStyle(
                color: AppTheme.textSecondaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
            style: Theme.of(context).textTheme.bodyLarge,
          ),
        ),
        const SizedBox(height: 16),

        // Risk Input Section
        Text('Risk Management', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 8),

        // Quick Risk Buttons
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _buildQuickRiskButton(0.5, context),
            _buildQuickRiskButton(1.0, context),
            _buildQuickRiskButton(2.0, context),
            _buildQuickRiskButton(3.0, context),
            _buildQuickRiskButton(5.0, context),
          ],
        ),
        const SizedBox(height: 16),

        // Risk Percent and Amount Inputs
        Row(
          children: [
            // Risk Percent
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Risk %', style: Theme.of(context).textTheme.labelLarge),
                  const SizedBox(height: 4),
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: _riskPercentController,
                      focusNode: _riskPercentFocus,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) =>
                          FocusScope.of(context).unfocus(),
                      onEditingComplete: () =>
                          FocusScope.of(context).unfocus(),
                      decoration: InputDecoration(
                        hintText: '%',
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        suffixText: '%',
                        suffixStyle: TextStyle(
                          color: AppTheme.textSecondaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 16),

            // Risk Amount
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Risk \$',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 4),
                  Container(
                    decoration: BoxDecoration(
                      color: Theme.of(context).cardColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: TextField(
                      controller: _riskAmountController,
                      focusNode: _riskAmountFocus,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      textInputAction: TextInputAction.done,
                      onSubmitted: (_) =>
                          FocusScope.of(context).unfocus(),
                      onEditingComplete: () =>
                          FocusScope.of(context).unfocus(),
                      decoration: InputDecoration(
                        hintText: '\$',
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        prefixText: '\$',
                        prefixStyle: TextStyle(
                          color: AppTheme.textSecondaryColor,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: Theme.of(context).textTheme.bodyLarge,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          'Quick risk buttons or enter custom %/\$ amount',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: AppTheme.textSecondaryColor,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickRiskButton(double percent, BuildContext context) {
    final isSelected = ref.watch(
      appStateProvider.select((state) => state.riskPercent == percent),
    );

    return GestureDetector(
      onTap: () => _setQuickRisk(percent),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryColor : AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppTheme.primaryColor
                : AppTheme.textSecondaryColor.withAlpha(76),
            width: 1,
          ),
        ),
        child: Text(
          '${percent.toStringAsFixed(percent.truncateToDouble() == percent ? 0 : 1)}%',
          style: TextStyle(
            color: isSelected ? Colors.white : AppTheme.textColor,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ),
    );
  }
}
