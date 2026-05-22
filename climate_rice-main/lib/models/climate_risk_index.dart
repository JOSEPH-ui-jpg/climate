class ClimateRiskIndex {
  final String regionLabel;
  final String overallLevel;
  final double floodRisk;
  final double droughtRisk;
  final double typhoonRisk;

  const ClimateRiskIndex({
    required this.regionLabel,
    required this.overallLevel,
    required this.floodRisk,
    required this.droughtRisk,
    required this.typhoonRisk,
  });

  List<(String, double)> get risks => [
        ('Flood Risk', floodRisk),
        ('Drought Risk', droughtRisk),
        ('Typhoon Risk', typhoonRisk),
      ];
}
