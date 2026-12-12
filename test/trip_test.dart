import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/models/trip.dart';

void main() {
  final trip = Trip(
    id: '1',
    countryId: 'TN',
    start: DateTime(2027, 7, 10),
    end: DateTime(2027, 7, 12),
    notes: 'Djerba',
  );

  test('toJson puis fromJson redonne le même voyage', () {
    final copy = Trip.fromJson(trip.toJson());

    expect(copy.id, '1');
    expect(copy.countryId, 'TN');
    expect(copy.start, trip.start);
    expect(copy.end, trip.end);
    expect(copy.notes, 'Djerba');
  });

  test('days compte le premier et le dernier jour', () {
    expect(trip.days, 3);
  });

  test('fromJson sans notes donne un texte vide', () {
    final t = Trip.fromJson({
      'id': '2',
      'countryId': 'JP',
      'start': '2027-01-01T00:00:00.000',
      'end': '2027-01-01T00:00:00.000',
    });
    expect(t.notes, '');
    expect(t.days, 1);
  });

  test('formatDate ajoute les zéros', () {
    expect(formatDate(DateTime(2027, 7, 5)), '05/07/2027');
  });
}