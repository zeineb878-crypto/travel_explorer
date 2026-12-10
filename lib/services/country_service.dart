import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/country.dart';
import 'api_exception.dart';

class CountryService {
  // La clé arrive au lancement (--dart-define-from-file=env.json)
  static const _apiKey = String.fromEnvironment('RC_API_KEY');
  static const _host = 'api.restcountries.com';
  static const _fields =
      'names.common,codes.alpha_2,flag.url_png,capitals,region,'
      'population,currencies,coordinates,area.kilometers';

  Future<List<Country>> fetchAll() async {
    if (_apiKey.isEmpty) {
      throw ApiException(
        'API key missing: run with --dart-define-from-file=env.json',
        canRetry: false,
      );
    }

    final countries = <Country>[];
    var offset = 0;
    var more = true;

    try {
      while (more && offset < 300) {
        // 300 = limite de sécurité, on ne boucle jamais à l'infini
        final res = await http.get(
          Uri.https(_host, '/countries/v5', {
            'limit': '100',
            'offset': '$offset',
            'response_fields': _fields,
          }),
          headers: {'Authorization': 'Bearer $_apiKey'},
        ).timeout(const Duration(seconds: 15));

        _check(res);

        final body = jsonDecode(res.body);
        final data = body is Map ? body['data'] : null;
        if (data is! Map) {
          throw ApiException('Unexpected response from the server');
        }

        final objects = (data['objects'] as List?) ?? [];
        countries.addAll(
          objects.map((j) => Country.fromJson(j as Map<String, dynamic>)),
        );

        more = (data['meta'] as Map?)?['more'] == true;
        offset += 100;
      }
    } on TimeoutException {
      throw ApiException('The server took too long to answer');
    } on http.ClientException {
      throw ApiException('Check your internet connection');
    } on FormatException {
      throw ApiException('Unexpected response from the server');
    }

    if (countries.isEmpty) throw ApiException('No countries found');
    return countries;
  }

  // Traduit le code HTTP en message (tableau du cours, session 6)
  void _check(http.Response res) {
    switch (res.statusCode) {
      case 200:
        return;
      case 401 || 403:
        throw ApiException('API key problem: check your setup',
            canRetry: false);
      case 429:
        throw ApiException('Monthly limit reached, try later',
            canRetry: false);
      case >= 500:
        throw ApiException('Server error, try again later');
      default:
        throw ApiException('Request error ${res.statusCode}',
            canRetry: false);
    }
  }
}