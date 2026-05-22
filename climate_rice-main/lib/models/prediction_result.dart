import 'package:climate_rice/models/feature_importance.dart';
import 'package:climate_rice/models/field_input.dart';
import 'package:climate_rice/models/ranked_variety.dart';

class PredictionResult {
  final String topVariety;
  final String topTag;
  final double confidence;
  final String plantingWindow;
  final String explanation;
  final List<RankedVariety> rankedVarieties;
  final List<FeatureImportance> featureImportance;
  final FieldInput input;

  const PredictionResult({
    required this.topVariety,
    required this.topTag,
    required this.confidence,
    required this.plantingWindow,
    required this.explanation,
    required this.rankedVarieties,
    required this.featureImportance,
    required this.input,
  });

  String get shareSummary => '''
RiceAdvisor PH — Recommendation
Top variety: $topVariety ($topTag)
Confidence: ${(confidence * 100).toStringAsFixed(0)}%
Planting window: $plantingWindow
Season: ${input.season} | Risk: ${input.climateRisk}
Soil: ${input.soilType} | N:${input.nitrogen.toInt()} P:${input.phosphorus.toInt()} K:${input.potassium.toInt()}
''';

  Map<String, dynamic> toJson() => {
        'topVariety': topVariety,
        'topTag': topTag,
        'confidence': confidence,
        'plantingWindow': plantingWindow,
        'explanation': explanation,
        'rankedVarieties': rankedVarieties.map((e) => e.toJson()).toList(),
        'featureImportance':
            featureImportance.map((e) => e.toJson()).toList(),
        'input': input.toJson(),
      };

  factory PredictionResult.fromJson(Map<String, dynamic> json) =>
      PredictionResult(
        topVariety: json['topVariety'] as String,
        topTag: json['topTag'] as String,
        confidence: (json['confidence'] as num).toDouble(),
        plantingWindow: json['plantingWindow'] as String,
        explanation: json['explanation'] as String,
        rankedVarieties: (json['rankedVarieties'] as List)
            .map((e) => RankedVariety.fromJson(e as Map<String, dynamic>))
            .toList(),
        featureImportance: (json['featureImportance'] as List)
            .map((e) => FeatureImportance.fromJson(e as Map<String, dynamic>))
            .toList(),
        input: FieldInput.fromJson(json['input'] as Map<String, dynamic>),
      );
}
