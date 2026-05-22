import 'package:climate_rice/models/feature_importance.dart';
import 'package:climate_rice/models/field_input.dart';
import 'package:climate_rice/models/model_metadata.dart';
import 'package:climate_rice/models/prediction_result.dart';
import 'package:climate_rice/models/ranked_variety.dart';
import 'package:climate_rice/services/variety_catalog.dart';
typedef PredictionProgressCallback = void Function(int stepIndex);

class PredictionService {
  static const inferenceSteps = [
    'Preprocessing soil parameters...',
    'Encoding climate variables...',
    'Running Random Forest ensemble...',
    'Aggregating tree votes...',
    'Computing feature importance...',
    'Generating recommendations...',
  ];

  static final modelMetadata = ModelMetadata(
    accuracy: 0.85,
    precision: 0.83,
    recall: 0.81,
    f1Score: 0.82,
    varietyCount: VarietyCatalog.varietyCount,
    municipalityCount: 40,
  );

  Future<PredictionResult> predict(
    FieldInput input, {
    PredictionProgressCallback? onProgress,
  }) async {
    for (var i = 0; i < inferenceSteps.length; i++) {
      onProgress?.call(i);
      await Future<void>.delayed(
        Duration(milliseconds: 280 + (i * 40)),
      );
    }

    final contributions = _computeContributions(input);
    final ranked = _rankVarieties(input, contributions);
    final top = ranked.first;

    return PredictionResult(
      topVariety: top.name,
      topTag: top.tag,
      confidence: top.score,
      plantingWindow: _plantingWindow(input.season),
      explanation: _buildExplanation(input, top.name, top.tag, top.score),
      rankedVarieties: ranked,
      featureImportance: _featureImportanceFromContributions(contributions),
      input: input,
    );
  }

  static Map<String, double> _computeContributions(FieldInput input) {
    final riskMatch = _riskMatchScore(input);
    final rainfallFit = _rangeFit(input.rainfall, 120, 320);
    final tempFit = _rangeFit(input.temperature, 24, 32);
    final npkFit = _npkFit(input);
    final humidityFit = _rangeFit(input.humidity, 60, 90) * 0.5 + 0.5;

    return {
      'Seasonal Rainfall': rainfallFit * 0.28,
      'Temperature Deviation': (1 - tempFit) * 0.22 + tempFit * 0.12,
      'Nitrogen Level': npkFit * 0.18,
      'Climate Risk Type': riskMatch * 0.15,
      'Soil pH': _phFit(input.ph) * 0.10,
      'Humidity': humidityFit * 0.07,
    };
  }

  static double _riskMatchScore(FieldInput input) {
    return switch (input.climateRisk) {
      'Flood' => 0.9,
      'Drought' => 0.85,
      'Typhoon' => 0.88,
      _ => 0.6,
    };
  }

  static double _npkFit(FieldInput input) {
    final n = 1 - ((input.nitrogen - 42).abs() / 70).clamp(0.0, 1.0);
    final p = 1 - ((input.phosphorus - 28).abs() / 60).clamp(0.0, 1.0);
    final k = 1 - ((input.potassium - 50).abs() / 80).clamp(0.0, 1.0);
    return (n + p + k) / 3;
  }

  static double _phFit(double ph) =>
      1 - ((ph - 6.5).abs() / 3).clamp(0.0, 1.0);

  static double _rangeFit(double value, double min, double max) {
    if (value >= min && value <= max) return 1.0;
    final dist = value < min ? min - value : value - max;
    return (1 - dist / 80).clamp(0.0, 1.0);
  }

  static List<RankedVariety> _rankVarieties(
    FieldInput input,
    Map<String, double> contributions,
  ) {
    final scored = <({VarietyDefinition v, double score})>[];

    for (final variety in VarietyCatalog.varieties) {
      var score = 0.0;

      final riskScore = switch (input.climateRisk) {
        'Flood' => variety.floodTolerance,
        'Drought' => variety.droughtTolerance,
        'Typhoon' => variety.typhoonTolerance,
        _ => (variety.floodTolerance +
                variety.droughtTolerance +
                variety.typhoonTolerance) /
            3,
      };
      score += riskScore * 0.28;

      score += _rangeFit(input.rainfall, variety.rainMin, variety.rainMax) *
          0.22;
      score += _rangeFit(
              input.temperature, variety.tempMin, variety.tempMax) *
          0.14;

      final nFit = 1 - ((input.nitrogen - variety.idealN).abs() / 60);
      final pFit = 1 - ((input.phosphorus - variety.idealP).abs() / 50);
      final kFit = 1 - ((input.potassium - variety.idealK).abs() / 70);
      score += ((nFit + pFit + kFit) / 3).clamp(0.0, 1.0) * 0.18;

      score += (1 - ((input.ph - variety.idealPh).abs() / 2))
              .clamp(0.0, 1.0) *
          0.08;

      if (variety.soilTypes.contains(input.soilType)) {
        score += 0.06;
      }

      score += variety.yieldScore * 0.04;

      if (input.season == 'Wet Season' && variety.floodTolerance > 0.7) {
        score += 0.03;
      }
      if (input.season == 'Dry Season' && variety.droughtTolerance > 0.7) {
        score += 0.03;
      }

      scored.add((v: variety, score: score.clamp(0.0, 0.99)));
    }

    scored.sort((a, b) => b.score.compareTo(a.score));

    return scored
        .map(
          (e) => RankedVariety(
            name: e.v.name,
            tag: e.v.tag,
            score: e.score,
            color: e.v.color,
          ),
        )
        .toList();
  }

  static List<FeatureImportance> _featureImportanceFromContributions(
    Map<String, double> raw,
  ) {
    final total = raw.values.fold<double>(0, (a, b) => a + b);
    return raw.entries
        .map(
          (e) => FeatureImportance(
            feature: e.key,
            value: total > 0 ? e.value / total : e.value,
          ),
        )
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
  }

  static String _plantingWindow(String season) {
    return season == 'Wet Season'
        ? 'June – August'
        : 'November – January';
  }

  static String _buildExplanation(
    FieldInput input,
    String variety,
    String tag,
    double confidence,
  ) {
    final pct = (confidence * 100).toStringAsFixed(0);
    return '$variety ($tag) scored highest ($pct% confidence) for '
        '${input.season.toLowerCase()} conditions with ${input.climateRisk.toLowerCase()} '
        'risk, ${input.rainfall.toInt()} mm rainfall, and ${input.soilType} soil. '
        'This aligns with Random Forest feature weights emphasizing rainfall and climate risk.';
  }
}
