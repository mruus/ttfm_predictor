# TTFM Predictor

A professional Forex trading calculator app designed specifically for TTrades students. This app focuses on risk-first calculations with a clean, modern dark theme interface.

## Features

### 🎯 Core Functionality

- **Position Size Calculator**: Accurately calculates lot size based on risk parameters
- **Risk Management**: Shows exact dollar amount at risk if stop loss hits
- **Reward Predictions**: Calculates potential profits at different R multiples (0.5R, 1R, 1.5R, etc.)
- **Live Price Integration**: Fetch real-time Forex rates via ForexRateAPI.com
- **MT4/MT5 Integration**: One-tap copy of calculated lot sizes to clipboard

### 📱 Screens

1. **Main Predictor Screen**
   - Currency pair selector (30+ pairs, default GBPJPY)
   - Live price fetch + manual price input
   - Account balance input (default $10,000)
   - Risk percentage quick buttons (0.5%, 1%, 2%, 3%, 5%) + custom input
   - Stop loss and take profit price inputs
   - Big, bold results display with copy functionality

2. **Settings Screen**
   - Secure API key storage for ForexRateAPI.com
   - Customizable reward levels (R multiples)
   - Default balance and risk percentage settings
   - App information and reset options

### 🎨 Design

- **Dark Theme Only**: Black background with purple accents
- **Clean Cards**: Modern card-based layout with subtle shadows
- **Big Numbers**: Emphasis on important calculations
- **Color Coding**:
  - Purple: Primary actions and highlights
  - Green: Copy/success actions
  - Red: Risk/warning indicators
  - Orange: JPY pair indicators

## Technical Stack

### Dependencies

- **Flutter 3.24+** with null safety
- **Riverpod 2.5+**: State management
- **http**: API calls to ForexRateAPI.com
- **flutter_secure_storage**: Secure API key storage
- **intl**: Internationalization support

### Architecture

```
lib/
├── core/
│   ├── app_theme.dart      # Dark theme configuration
│   └── providers.dart      # Riverpod providers
├── models/
│   ├── forex_pair.dart     # Currency pair data model
│   ├── calculation.dart    # Position size calculations
│   └── app_state.dart      # App state management
├── services/
│   ├── forex_api_service.dart    # ForexRateAPI integration
│   └── secure_storage_service.dart # Secure storage
├── features/
│   ├── calculator/         # Main calculator screen
│   └── settings/           # Settings screen
└── widgets/
    ├── pair_selector.dart      # Currency pair dropdown
    ├── price_input.dart        # Price input with live fetch
    ├── balance_risk_input.dart # Balance and risk inputs
    ├── stop_loss_take_profit.dart # SL/TP inputs
    └── results_display.dart    # Calculation results
```

## Calculation Logic

### Position Size Formula

```
Lots = Risk$ / (SL pips × pip value per lot)
```

### Pip Values

- **Non-JPY pairs**: 0.0001 (e.g., EURUSD, GBPUSD)
- **JPY pairs**: 0.01 (e.g., USDJPY, GBPJPY)

### Risk Calculation

```
Risk$ = Balance × Risk% / 100
```

### Reward Calculation

```
Reward$ = Lots × pips_to_target × pip_value
```

## Setup Instructions

### 1. Prerequisites

- Flutter SDK 3.24 or higher
- Android Studio / VS Code with Flutter extension
- iOS: macOS with Xcode (for iOS builds)
- Android: Android Studio (for Android builds)

### 2. Installation

```bash
# Clone the repository
git clone <repository-url>
cd ttfm_predictor

# Install dependencies
flutter pub get

# Run the app
flutter run
```

### 3. API Key Setup

1. Get an API key from [ForexRateAPI.com](https://forexrateapi.com)
2. Open the app and navigate to Settings
3. Enter your API key in the "ForexRateAPI.com Key" section
4. Tap "Save API Key"

### 4. Environment Configuration

Copy `.env.example` to `.env` and add your API key:

```
FOREX_RATE_API_KEY=your_api_key_here
```

## Usage Guide

### Basic Workflow

1. **Select Currency Pair**: Choose from 30+ Forex pairs (default: GBPJPY)
2. **Set Current Price**: Enter manually or tap "Live Price" to fetch
3. **Configure Risk**:
   - Enter account balance (default: $10,000)
   - Set risk percentage (quick buttons or custom)
4. **Set Stop Loss**: Enter stop loss price (required)
5. **Optional Take Profit**: Enter take profit price for 1R calculation
6. **View Results**:
   - Position size in lots (tap to copy for MT4/MT5)
   - Risk amount if SL hits
   - Reward predictions for configured R levels

### Settings Configuration

1. **API Key**: Required for live price fetching
2. **Reward Levels**: Add/remove R multiples (default: 0.5, 1.0, 1.5, 2.0, 2.5, 3.0)
3. **Defaults**: Set default balance and risk percentage
4. **Reset**: Restore all settings to defaults

## Development

### Building for Production

```bash
# Build for Android
flutter build apk --release

# Build for iOS
flutter build ios --release

# Build for Web
flutter build web --release
```

### Testing

```bash
# Run unit tests
flutter test

# Run widget tests
flutter test test/widget_test.dart
```

### Code Analysis

```bash
# Analyze code for issues
flutter analyze

# Format code
flutter format lib/
```

## Security Notes

- API keys are stored securely using `flutter_secure_storage`
- No sensitive data is hardcoded in the source
- All API calls use HTTPS
- The app follows Flutter security best practices

## Supported Currency Pairs

### Major Pairs

- EURUSD, GBPUSD, USDJPY, USDCHF, AUDUSD, USDCAD, NZDUSD

### GBP Pairs (Default: GBPJPY)

- GBPJPY, GBPCHF, GBPCAD, GBPAUD, GBPNZD

### EUR Pairs

- EURGBP, EURJPY, EURCHF, EURCAD, EURAUD, EURNZD

### Other JPY Pairs

- AUDJPY, CADJPY, CHFJPY, NZDJPY

### Crosses

- AUDCAD, AUDCHF, AUDNZD, CADCHF, CHFCAD, NZDCAD, NZDCHF

### Exotics

- USDSEK, USDNOK, USDDKK

## Troubleshooting

### Common Issues

1. **Live Price Not Fetching**
   - Check internet connection
   - Verify API key in Settings
   - Ensure API key has sufficient credits

2. **Calculation Errors**
   - Ensure all required fields are filled
   - Verify stop loss price is different from current price
   - Check that balance and risk values are positive numbers

3. **App Crashes**
   - Clear app cache/data
   - Reinstall the app
   - Check for Flutter updates

### Error Messages

- "API key not set": Add API key in Settings
- "Failed to fetch price": Check API key validity and internet connection
- "Invalid input": Verify all input values are valid numbers

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests if applicable
5. Submit a pull request

## License

This project is proprietary software developed for TTrades students. All rights reserved.

## Support

For issues, feature requests, or questions:

- Check the [Troubleshooting](#troubleshooting) section
- Review the calculation formulas
- Verify your API key configuration

---

**Built for TTrades Students • Risk-First Philosophy • Professional Grade**
