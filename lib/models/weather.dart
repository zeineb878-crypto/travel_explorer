class Weather {
  Weather({
    required this.temperature,
    required this.windSpeed,
    required this.code,
    required this.isDay,
  });

  final double temperature; // °C
  final double windSpeed; // km/h
  final int code; // code météo WMO (0 = ciel clair, 61 = pluie...)
  final bool isDay;

  // Lit la partie "current" de la réponse Open-Meteo.
  // Si un champ manque, on lance une FormatException (attrapée par le service)
  // au lieu d'afficher une fausse valeur comme 0 °C.
  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'];
    if (current is! Map<String, dynamic>) {
      throw const FormatException('No "current" in the weather response');
    }

    return Weather(
      temperature: _toDouble(current['temperature_2m']),
      windSpeed: _toDouble(current['wind_speed_10m']),
      code: _toDouble(current['weather_code']).toInt(),
      isDay: current['is_day'] == 1,
    );
  }

  // Le JSON peut donner 21 (int) ou 21.4 (double) : on passe par num
  static double _toDouble(Object? value) {
    if (value is num) return value.toDouble();
    throw FormatException('Not a number: $value');
  }

  // Traduction du code WMO en texte (tableau de la doc Open-Meteo)
  String get description => switch (code) {
    0 => 'Clear sky',
    1 || 2 => 'Partly cloudy',
    3 => 'Overcast',
    45 || 48 => 'Fog',
    >= 51 && <= 57 => 'Drizzle',
    >= 61 && <= 67 => 'Rain',
    >= 71 && <= 77 => 'Snow',
    >= 80 && <= 82 => 'Rain showers',
    85 || 86 => 'Snow showers',
    >= 95 => 'Thunderstorm',
    _ => 'Unknown',
  };
}