import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/services/currency_service.dart';

void main() {
  test('parseCurrencies lit une Map {code: nom}', () {
    final codes = CurrencyService.parseCurrencies({
      'EUR': 'Euro',
      'USD': 'US Dollar',
    });
    expect(codes, {'EUR', 'USD'});
  });

  test('parseCurrencies lit une liste de codes', () {
    final codes = CurrencyService.parseCurrencies(['EUR', 'JPY']);
    expect(codes.contains('JPY'), true);
    expect(codes.contains('TND'), false); // TND n'est pas supportée
  });

  test('parseCurrencies refuse un format inconnu', () {
    expect(() => CurrencyService.parseCurrencies('oops'),
        throwsFormatException);
  });
}