import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/models/country.dart';

void main() {
  test('parse un pays normal (Afghanistan)', () {
    final json = {
      'names': {'common': 'Afghanistan'},
      'codes': {'alpha_2': 'AF'},
      'flag': {'url_png': 'https://flags.restcountries.com/v5/w640/af.png'},
      'capitals': [
        {'name': 'Kabul'}
      ],
      'region': 'Asia',
      'area': {'kilometers': 652230},
      'coordinates': {'lat': 33, 'lng': 65},
      'currencies': [
        {'code': 'AFN'}
      ],
      'population': 43844000,
    };

    final c = Country.fromJson(json);

    expect(c.name, 'Afghanistan');
    expect(c.capital, 'Kabul');
    expect(c.currency, 'AFN');
    expect(c.lat, 33.0); // le JSON donnait un int, on obtient un double
    expect(c.id, 'AF');
  });

  test('code et drapeau vides (Abkhazia)', () {
    final json = {
      'names': {'common': 'Abkhazia'},
      'codes': {'alpha_2': ''},
      'flag': {'url_png': ''},
    };

    final c = Country.fromJson(json);

    expect(c.flagUrl, '');
    expect(c.id, 'Abkhazia'); // on retombe sur le nom
  });

  test('capitale manquante', () {
    final c = Country.fromJson({
      'names': {'common': 'Nowhere'},
    });

    expect(c.capital, '-');
    expect(c.population, 0);
    expect(c.lat, isNull);
  });
}