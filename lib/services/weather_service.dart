import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/weather.dart';
import 'api_exception.dart';

// Deuxième API (DH-05) : la météo à partir des coordonnées du pays.
// Open-Meteo est gratuite et n'a pas besoin de clé.
class WeatherService {
  static const _host = 'api.open-meteo.com';

  Future<Weather> fetch(double lat, double lng) async {
    try {
      final res = await http.get(
        Uri.https(_host, '/v1/forecast', {
          'latitude': '$lat',
          'longitude': '$lng',
          'current': 'temperature_2m,weather_code,wind_speed_10m,is_day',
        }),
      ).timeout(const Duration(seconds: 10));

      // 400 = coordonnées refusées : réessayer ne changera rien
      if (res.statusCode == 400) {
        throw ApiException('Weather not available for this place',
            canRetry: false);
      }
      if (res.statusCode != 200) {
        throw ApiException('Weather server error, try again later');
      }

      final body = jsonDecode(res.body);
      if (body is! Map<String, dynamic>) {
        throw const FormatException('Weather response is not an object');
      }
      return Weather.fromJson(body);
    } on TimeoutException {
      throw ApiException('The weather server took too long to answer');
    } on http.ClientException {
      throw ApiException('Check your internet connection');
    } on FormatException {
      throw ApiException('Unexpected weather data', canRetry: false);
    }
  }
}