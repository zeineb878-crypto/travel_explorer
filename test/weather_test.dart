import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/models/weather.dart';

void main() {
  test('Weather.fromJson accepte une température entière', () {
    final w = Weather.fromJson({
      'current': {
        'temperature_2m': 21, // int, pas double
        'wind_speed_10m': 14.2,
        'weather_code': 3,
        'is_day': 1,
      },
    });

    expect(w.temperature, 21.0);
    expect(w.description, 'Overcast');
    expect(w.isDay, true);
  });

  test('Weather.fromJson lance une FormatException si "current" manque', () {
    expect(() => Weather.fromJson({}), throwsFormatException);
  });

  test('un code inconnu donne "Unknown"', () {
    final w = Weather.fromJson({
      'current': {
        'temperature_2m': 0,
        'wind_speed_10m': 0,
        'weather_code': 42,
        'is_day': 0,
      },
    });
    expect(w.description, 'Unknown');
  });
}