import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import 'package:climate_rice/models/climate_risk_index.dart';
import 'package:climate_rice/models/field_input.dart';
import 'package:climate_rice/models/model_metadata.dart';
import 'package:climate_rice/models/prediction_record.dart';
import 'package:climate_rice/models/prediction_result.dart';
import 'package:climate_rice/models/user_profile.dart';
import 'package:climate_rice/models/weather_snapshot.dart';
import 'package:climate_rice/services/climate_risk_service.dart';
import 'package:climate_rice/services/prediction_service.dart';
import 'package:climate_rice/services/storage_service.dart';
import 'package:climate_rice/services/variety_catalog.dart';
import 'package:climate_rice/services/weather_service.dart';
import 'package:climate_rice/theme/app_theme.dart';

class HistorySummary {
  final int predictionCount;
  final double avgConfidence;
  final int seasonCount;

  const HistorySummary({
    required this.predictionCount,
    required this.avgConfidence,
    required this.seasonCount,
  });

  String get avgConfidenceLabel =>
      predictionCount == 0 ? '—' : '${(avgConfidence * 100).toInt()}%';
}

class AppState extends ChangeNotifier {
  final StorageService _storage = StorageService();
  final PredictionService _predictionService = PredictionService();
  final WeatherService _weatherService = WeatherService();
  final ClimateRiskService _climateRiskService = ClimateRiskService();

  bool isLoading = true;
  UserProfile profile = UserProfile.defaults;
  List<PredictionRecord> history = [];
  FieldInput? lastInput;
  PredictionResult? lastResult;

  ModelMetadata get modelMetadata => PredictionService.modelMetadata;

  Future<void> initialize() async {
    isLoading = true;
    notifyListeners();

    profile = await _storage.loadProfile();
    history = await _storage.loadPredictions();
    final lastJson = await _storage.loadLastInputJson();
    if (lastJson != null) {
      lastInput = FieldInput.fromJson(lastJson);
    }
    if (history.isNotEmpty) {
      lastResult = history.first.result;
      lastInput ??= history.first.result.input;
    }

    isLoading = false;
    notifyListeners();
  }

  WeatherSnapshot get weather => _weatherService.build(
        profile: profile,
        lastInput: lastInput,
      );

  ClimateRiskIndex get climateRisk => _climateRiskService.compute(
        profile: profile,
        input: lastInput,
      );

  List<({String label, String value, String icon, String subtitle, Color color})>
      get dashboardStats {
    final meta = modelMetadata;
    return [
      (
        label: 'Model Accuracy',
        value: meta.accuracyLabel,
        icon: '🎯',
        subtitle: 'Random Forest',
        color: AppTheme.leaf,
      ),
      (
        label: 'Varieties Tracked',
        value: '${meta.varietyCount}',
        icon: '🌱',
        subtitle: 'NSIC certified',
        color: const Color(0xFF2196F3),
      ),
      (
        label: 'Municipalities',
        value: '${meta.municipalityCount}+',
        icon: '🗺️',
        subtitle: 'E. Visayas',
        color: const Color(0xFFFF9800),
      ),
      (
        label: 'Predictions Made',
        value: '${history.length}',
        icon: '📊',
        subtitle: 'Your records',
        color: const Color(0xFF9C27B0),
      ),
    ];
  }

  HistorySummary get historySummary {
    if (history.isEmpty) {
      return const HistorySummary(
        predictionCount: 0,
        avgConfidence: 0,
        seasonCount: 0,
      );
    }
    final avg = history
            .map((h) => h.result.confidence)
            .reduce((a, b) => a + b) /
        history.length;
    final seasons =
        history.map((h) => h.result.input.season).toSet().length;
    return HistorySummary(
      predictionCount: history.length,
      avgConfidence: avg,
      seasonCount: seasons,
    );
  }

  Future<void> updateProfile(UserProfile updated) async {
    profile = updated;
    await _storage.saveProfile(profile);
    notifyListeners();
  }

  Future<PredictionResult> runPrediction(
    FieldInput input, {
    void Function(int step)? onProgress,
  }) async {
    lastInput = input;
    await _storage.saveLastInputJson(input.toJson());

    final result = await _predictionService.predict(
      input,
      onProgress: onProgress,
    );

    lastResult = result;
    final record = PredictionRecord(
      id: const Uuid().v4(),
      createdAt: DateTime.now(),
      result: result,
    );
    history = [record, ...history.where((r) => r.id != record.id)];
    await _storage.savePredictions(history);
    notifyListeners();
    return result;
  }

  Future<void> clearHistory() async {
    history = [];
    lastResult = null;
    await _storage.clearHistory();
    notifyListeners();
  }

  static List<String> get soilTypes => VarietyCatalog.soilTypes;
  static List<String> get climateRisks => VarietyCatalog.climateRisks;
  static List<String> get seasons => VarietyCatalog.seasons;
}
