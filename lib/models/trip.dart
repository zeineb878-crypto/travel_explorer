// Un voyage prévu (PE-01) : destination, dates et notes.
class Trip {
  Trip({
    required this.id,
    required this.countryId,
    required this.start,
    required this.end,
    this.notes = '',
  });

  final String id; // identifiant unique du voyage (pour le supprimer)
  final String countryId; // = country.id (code, ou nom si le code est vide)
  final DateTime start;
  final DateTime end;
  final String notes;

  // Nombre de jours, premier et dernier jour compris (10 -> 12 = 3 jours).
  // On passe en UTC pour éviter l'heure d'été : sinon une différence de
  // 6 jours et 23 h donnerait 6 au lieu de 7. Servira pour Trip budget.
  int get days {
    final a = DateTime.utc(start.year, start.month, start.day);
    final b = DateTime.utc(end.year, end.month, end.day);
    return b.difference(a).inDays + 1;
  }

  // shared_preferences ne sait pas stocker un objet :
  // on le transforme en Map, puis en texte avec jsonEncode (cours session 6)
  Map<String, dynamic> toJson() => {
    'id': id,
    'countryId': countryId,
    'start': start.toIso8601String(),
    'end': end.toIso8601String(),
    'notes': notes,
  };

  factory Trip.fromJson(Map<String, dynamic> json) => Trip(
    id: json['id'] as String,
    countryId: json['countryId'] as String,
    start: DateTime.parse(json['start'] as String),
    end: DateTime.parse(json['end'] as String),
    notes: json['notes'] as String? ?? '',
  );
}

// 5/7/2027 -> "05/07/2027"
String formatDate(DateTime d) {
  final day = d.day.toString().padLeft(2, '0');
  final month = d.month.toString().padLeft(2, '0');
  return '$day/$month/${d.year}';
}