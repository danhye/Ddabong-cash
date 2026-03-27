class AuthException implements Exception {
  final String code;
  final String message;

  AuthException({required this.code, required String message})
      : message = _sanitize(message);

  static String _sanitize(String msg) {
    // Matches "field : message" or "field: message"
    final regex = RegExp(r'^.*?\s?:\s?');
    if (regex.hasMatch(msg)) {
      return msg.replaceFirst(regex, '').trim();
    }
    return msg;
  }

  @override
  String toString() => message;
}
