class FeatureImportance {
  final String feature;
  final double value;

  const FeatureImportance({required this.feature, required this.value});

  Map<String, dynamic> toJson() => {'feature': feature, 'value': value};

  factory FeatureImportance.fromJson(Map<String, dynamic> json) =>
      FeatureImportance(
        feature: json['feature'] as String,
        value: (json['value'] as num).toDouble(),
      );
}
