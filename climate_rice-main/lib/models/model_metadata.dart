class ModelMetadata {
  final double accuracy;
  final double precision;
  final double recall;
  final double f1Score;
  final int varietyCount;
  final int municipalityCount;

  const ModelMetadata({
    required this.accuracy,
    required this.precision,
    required this.recall,
    required this.f1Score,
    required this.varietyCount,
    required this.municipalityCount,
  });

  String get accuracyLabel => '${(accuracy * 100).toStringAsFixed(0)}%';
  String get precisionLabel => '${(precision * 100).toStringAsFixed(0)}%';
  String get recallLabel => '${(recall * 100).toStringAsFixed(0)}%';
  String get f1Label => '${(f1Score * 100).toStringAsFixed(0)}%';
}
