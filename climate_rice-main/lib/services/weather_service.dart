import 'package:climate_rice/models/field_input.dart';
import 'package:climate_rice/models/user_profile.dart';
import 'package:climate_rice/models/weather_snapshot.dart';

class WeatherService {
  WeatherSnapshot build({
    required UserProfile profile,
    FieldInput? lastInput,
  }) {
    final input = lastInput;
    final month = DateTime.now().month;
    final isWetMonth = month >= 5 && month <= 10;

    final season = input?.season ??
        (isWetMonth ? 'Wet Season' : 'Dry Season');
    final temp = input?.temperature ?? _estimateTemperature(month);
    final rain = input?.rainfall ?? (isWetMonth ? 182.0 : 85.0);
    final humidity = input?.humidity ?? (isWetMonth ? 78.0 : 65.0);

    return WeatherSnapshot(
      location: '${profile.municipality}, ${profile.province}',
      condition: _conditionLabel(
        rainfall: rain,
        humidity: humidity,
        season: season,
      ),
      temperatureC: temp,
      rainfallMm: rain,
      seasonLabel: season.toUpperCase(),
    );
  }

  static double _estimateTemperature(int month) {
    if (month >= 3 && month <= 5) return 31;
    if (month >= 6 && month <= 9) return 29;
    if (month >= 10 && month <= 11) return 28;
    return 27;
  }

  static String _conditionLabel({
    required double rainfall,
    required double humidity,
    required String season,
  }) {
    String sky;
    if (rainfall > 250) {
      sky = 'Heavy rain';
    } else if (rainfall > 150) {
      sky = 'Rain showers';
    } else if (humidity > 80) {
      sky = 'Partly cloudy';
    } else {
      sky = 'Fair';
    }
    return '$sky · ${season.toUpperCase()}';
  }
}
