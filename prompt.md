You are an expert Flutter mobile developer. Build a complete, production-ready Flutter app called "TTFM Predictor".

Project goal: Simple predictor app exactly for TTrades students.
Only shows:

- If SL hits → how much $ I lose from account
- Lot size to copy into MT4/MT5
- If I win at different R levels (0.5R, 1R, 1.5R etc.) → how much $ I win
  Nothing more. Risk-first, clean, fast.

Use:

- Flutter 3.24+ null safety
- Riverpod 2.5
- http
- flutter_secure_storage
- Dark theme only

API: ForexRateAPI.com (user saves key in Settings)

Screens:

1. Main Predictor Screen
2. Settings Screen (API key + Reward levels list)

Main screen (exactly like TradeZella but focused on predict):

- Pair dropdown (30+ pairs, searchable, default GBPJPY)
- Live Price button + manual price field
- Balance (USD, default 10000)
- Max Risk % (quick buttons 0.5/1/2/3/5) OR fixed Risk $
- Stop Loss price
- Optional TP price (only used to show 1R if entered)
- BIG numbers:
  • Position size / lots (copy button for MT4/5)
  • Risk $ = "If lose → -$XX from account"
- Reward table (dynamic from Settings):
  0.5R → +$YY
  1.0R → +$ZZ
  1.5R → +$AA
  ... (every level user added in Settings)

Position size logic (must be 100% accurate):

- Pip = 0.0001 (non-JPY) or 0.01 (JPY pairs)
- Use live rate to calculate exact pip value in USD
- Lots = Risk$ / (SL pips × pip value per lot)
- Reward $ = Lots × pips_to_target × pip_value (for each R level)

Settings screen:

- Enter & save ForexRateAPI key (secure storage only – never in code)
- Reward levels list: user can add/edit/remove numbers (default: 0.5, 1.0, 1.5, 2.0, 2.5, 3.0)
- Save button

UI:

- Dark modern (black + purple accents)
- Green copy lot size button
- Clean cards, big bold numbers
- “Predict Loss & Wins” title

Security & structure:

- Same clean folder structure as before (core/config, features/calculator, etc.)
- pubspec.yaml with exact dependencies
- .env.example (no real key)
- Every file with full code + clear comments

Deliver the FULL project, one file at a time.
Make it simple, fast, easy to read – perfect for TTrades style.

Start now.

I created an initialized project but empty in the directory, so modify and build the app
