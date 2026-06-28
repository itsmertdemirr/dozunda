class AppFailure implements Exception {
  const AppFailure(this.userMessage, {this.technicalMessage, this.cause});

  final String userMessage;
  final String? technicalMessage;
  final Object? cause;

  @override
  String toString() => technicalMessage ?? userMessage;
}
