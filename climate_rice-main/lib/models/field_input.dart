class FieldInput {
  final double nitrogen;
  final double phosphorus;
  final double potassium;
  final double ph;
  final String soilType;
  final double temperature;
  final double rainfall;
  final double humidity;
  final String climateRisk;
  final String season;

  const FieldInput({
    required this.nitrogen,
    required this.phosphorus,
    required this.potassium,
    required this.ph,
    required this.soilType,
    required this.temperature,
    required this.rainfall,
    required this.humidity,
    required this.climateRisk,
    required this.season,
  });

  Map<String, dynamic> toJson() => {
        'nitrogen': nitrogen,
        'phosphorus': phosphorus,
        'potassium': potassium,
        'ph': ph,
        'soilType': soilType,
        'temperature': temperature,
        'rainfall': rainfall,
        'humidity': humidity,
        'climateRisk': climateRisk,
        'season': season,
      };

  factory FieldInput.fromJson(Map<String, dynamic> json) => FieldInput(
        nitrogen: (json['nitrogen'] as num).toDouble(),
        phosphorus: (json['phosphorus'] as num).toDouble(),
        potassium: (json['potassium'] as num).toDouble(),
        ph: (json['ph'] as num).toDouble(),
        soilType: json['soilType'] as String,
        temperature: (json['temperature'] as num).toDouble(),
        rainfall: (json['rainfall'] as num).toDouble(),
        humidity: (json['humidity'] as num).toDouble(),
        climateRisk: json['climateRisk'] as String,
        season: json['season'] as String,
      );

  FieldInput copyWith({
    double? nitrogen,
    double? phosphorus,
    double? potassium,
    double? ph,
    String? soilType,
    double? temperature,
    double? rainfall,
    double? humidity,
    String? climateRisk,
    String? season,
  }) {
    return FieldInput(
      nitrogen: nitrogen ?? this.nitrogen,
      phosphorus: phosphorus ?? this.phosphorus,
      potassium: potassium ?? this.potassium,
      ph: ph ?? this.ph,
      soilType: soilType ?? this.soilType,
      temperature: temperature ?? this.temperature,
      rainfall: rainfall ?? this.rainfall,
      humidity: humidity ?? this.humidity,
      climateRisk: climateRisk ?? this.climateRisk,
      season: season ?? this.season,
    );
  }
}
