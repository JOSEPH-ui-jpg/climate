class WeatherSnapshot {
  final String location;
  final String condition;
  final double temperatureC;
  final double rainfallMm;
  final String seasonLabel;

  const WeatherSnapshot({
    required this.location,
    required this.condition,
    required this.temperatureC,
    required this.rainfallMm,
    required this.seasonLabel,
  });
}
