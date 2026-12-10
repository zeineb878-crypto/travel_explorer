class Country {
  Country({
    required this.name,
    required this.code,
    required this.flagUrl,
    required this.capital,
    required this.region,
    required this.currency,
    required this.population,
    required this.area,
    this.lat,
    this.lng,
  });

  final String name;
  final String code;
  final String flagUrl;
  final String capital;
  final String region;
  final String currency;
  final int population;
  final double area;
  final double? lat;
  final double? lng;

  // Identifiant unique : le code, ou le nom si le code est vide (ex: Abkhazia)
  String get id => code.isNotEmpty ? code : name;

  factory Country.fromJson(Map<String, dynamic> json) {
    final capitals = json['capitals'] as List<dynamic>? ?? [];
    final currencies = json['currencies'] as List<dynamic>? ?? [];

    return Country(
      name: json['names']?['common'] as String? ?? 'Unknown',
      code: json['codes']?['alpha_2'] as String? ?? '',
      flagUrl: json['flag']?['url_png'] as String? ?? '',
      capital: capitals.isNotEmpty
          ? (capitals[0]['name'] as String? ?? '-')
          : '-',
      region: json['region'] as String? ?? 'Other',
      currency: currencies.isNotEmpty
          ? (currencies[0]['code'] as String? ?? '')
          : '',
      population: (json['population'] as num?)?.toInt() ?? 0,
      area: (json['area']?['kilometers'] as num?)?.toDouble() ?? 0,
      lat: (json['coordinates']?['lat'] as num?)?.toDouble(),
      lng: (json['coordinates']?['lng'] as num?)?.toDouble(),
    );
  }
}