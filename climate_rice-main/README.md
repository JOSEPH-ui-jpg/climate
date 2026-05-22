# RiceAdvisor PH

Climate-responsive rice variety recommendation app (Flutter), aligned with the research paper's Random Forest decision-support design.

## Project structure

```
lib/
├── main.dart                 # App entry & system UI setup
├── app.dart                  # MaterialApp + Provider (AppState)
├── state/
│   └── app_state.dart        # Shared app data & prediction flow
├── models/                   # FieldInput, PredictionResult, records, etc.
├── services/                 # RF scoring, weather, risks, local storage
├── theme/
│   └── app_theme.dart        # Colors, Poppins (Google Fonts), ThemeData
├── screens/
│   ├── splash_screen.dart    # Animated splash + rice grain pattern
│   ├── home_screen.dart      # Dashboard (weather, stats, varieties, risk, calendar)
│   ├── input_screen.dart     # Soil + climate sliders
│   ├── recommendation_screen.dart  # RF loading → results & explainability
│   ├── history_screen.dart   # Past predictions
│   └── about_screen.dart     # OSEMN, data sources, model metrics
└── widgets/
    ├── stat_card.dart
    ├── weather_strip.dart
    └── variety_chip.dart
```

## Design (from paper)

| Token | Value | Use |
|-------|-------|-----|
| Forest green | `#1B4332` → `#40916C` | Agricultural / ecology theme |
| Gold accent | `#FFB703` | Confidence scores |
| Explainability | Feature importance bars | RF transparency vs black-box |
| Disclaimer | Results screen | Decision-support, not replacing extension workers |
| OSEMN | About screen | Research methodology phases |

## Dynamic behavior

- **Predict tab** — sliders feed a real scoring engine (12 NSIC varieties); results are saved locally.
- **Dashboard** — weather, stats, top varieties, and risk index update from your latest prediction and profile.
- **History** — persisted predictions; tap a row to reopen results; clear via trash icon.
- **Profile** — tap name/location on the dashboard header to edit municipality and province.

## Run

```bash
flutter pub get
flutter run
```

## Analyze & test

```bash
flutter analyze
flutter test
```
