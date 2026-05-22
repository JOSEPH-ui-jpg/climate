import 'package:climate_rice/models/prediction_result.dart';

class PredictionRecord {
  final String id;
  final DateTime createdAt;
  final PredictionResult result;

  const PredictionRecord({
    required this.id,
    required this.createdAt,
    required this.result,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'createdAt': createdAt.toIso8601String(),
        'result': result.toJson(),
      };

  factory PredictionRecord.fromJson(Map<String, dynamic> json) =>
      PredictionRecord(
        id: json['id'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        result: PredictionResult.fromJson(
            json['result'] as Map<String, dynamic>),
      );
}
