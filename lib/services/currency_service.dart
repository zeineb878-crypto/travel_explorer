import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

// Twist "Trip budget" : taux de change avec Frankfurter (gratuit, sans clé).
class CurrencyService {
  static const _host = 'api.frankfurter.dev';

  // static = partagé par tous les CurrencyService : la liste des monnaies
  // est chargée UNE fois par lancement, pas à chaque écran de détail.
  static Set<String>? _supported;

  // Combien vaut 1 [from] en [to] ? (ex : 1 EUR = 1.08 USD)
  Future<double> fetchRate(String from, String to) async {
    if (from == to) return 1.0; // pas besoin d'appeler l'API

    try {
      final supported = await _fetchSupported();
      // On vérifie AVANT d'appeler : une monnaie inconnue donnerait une
      // erreur 4xx (cours session 6 : TND n'est pas supportée)
      if (!supported.contains(to)) {
        throw ApiException(
          '$to is not supported by Frankfurter: conversion not available',
          canRetry: false,
        );
      }

      final json = await _get('/v1/latest', {'from': from, 'to': to});
      final rates = json is Map ? json['rates'] : null;
      final rate = rates is Map ? rates[to] : null;
      if (rate is! num) {
        throw const FormatException('No rate in the response');
      }
      return rate.toDouble();
    } on TimeoutException {
      throw ApiException('The currency server took too long to answer');
    } on http.ClientException {
      throw ApiException('Check your internet connection');
    } on FormatException {
      throw ApiException('Unexpected currency data', canRetry: false);
    }
  }

  Future<Set<String>> _fetchSupported() async {
    final cached = _supported;
    if (cached != null) return cached;

    final codes = parseCurrencies(await _get('/v1/currencies'));
    _supported = codes;
    return codes;
  }

  // Accepte {"EUR": "Euro", ...} (Map) ou ["EUR", ...] (List) :
  // on garde seulement les codes. Publique pour pouvoir la tester.
  static Set<String> parseCurrencies(Object? json) {
    if (json is Map) return json.keys.map((k) => '$k').toSet();
    if (json is List) return json.map((c) => '$c').toSet();
    throw const FormatException('Unexpected currencies list');
  }

  Future<Object?> _get(String path, [Map<String, String>? query]) async {
    final res = await http
        .get(Uri.https(_host, path, query))
        .timeout(const Duration(seconds: 10));

    if (res.statusCode == 404 || res.statusCode == 422) {
      throw ApiException('Currency not available', canRetry: false);
    }
    if (res.statusCode != 200) {
      throw ApiException('Currency server error, try again later');
    }
    return jsonDecode(res.body);
  }
}