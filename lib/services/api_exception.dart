class ApiException implements Exception {
  ApiException(this.message, {this.canRetry = true});

  final String message;
  final bool canRetry; // faut-il afficher le bouton Retry ?

  @override
  String toString() => message;
}