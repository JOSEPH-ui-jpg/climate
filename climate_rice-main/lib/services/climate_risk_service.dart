import 'package:climate_rice/models/climate_risk_index.dart';
import 'package:climate_rice/models/field_input.dart';
import 'package:climate_rice/models/user_profile.dart';

class ClimateRiskService {
  ClimateRiskIndex compute({
    required UserProfile profile,
    FieldInput? input,
  }) {
    final rainfall = input?.rainfall ?? 180;
    final humidity = input?.humidity ?? 75;
    final temp = input?.temperature ?? 28;
    final riskType = input?.climateRisk ?? 'None';

    var flood = (rainfall / 400).clamp(0.15, 0.95);
    if (riskType == 'Flood') flood = (flood + 0.25).clamp(0.0, 1.0);
    if (humidity > 85) flood = (flood + 0.1).clamp(0.0, 1.0);

    var drought = (1 - rainfall / 350).clamp(0.1, 0.9);
    if (riskType == 'Drought') drought = (drought + 0.3).clamp(0.0, 1.0);
    if (temp > 32) drought = (drought + 0.15).clamp(0.0, 1.0);

    var typhoon = 0.45 + (humidity / 200);
    if (riskType == 'Typhoon') typhoon = (typhoon + 0.35).clamp(0.0, 1.0);
    if (DateTime.now().month >= 6 && DateTime.now().month <= 11) {
      typhoon = (typhoon + 0.12).clamp(0.0, 1.0);
    }

    final avg = (flood + drought + typhoon) / 3;
    final level = avg > 0.65
        ? 'HIGH'
        : avg > 0.45
            ? 'MODERATE'
            : 'LOW';

    return ClimateRiskIndex(
      regionLabel: '${profile.province} Climate Risk',
      overallLevel: level,
      floodRisk: flood.clamp(0.0, 1.0),
      droughtRisk: drought.clamp(0.0, 1.0),
      typhoonRisk: typhoon.clamp(0.0, 1.0),
    );
  }
}
