class AuthException implements Exception {
  final String message;
  const AuthException([this.message = 'Authentication failed. Please sign in again.']);
  @override
  String toString() => message;
}

class NotFoundException implements Exception {
  final String message;
  const NotFoundException([this.message = 'Resource not found.']);
  @override
  String toString() => message;
}

class UnauthorizedException implements Exception {
  final String message;
  const UnauthorizedException([this.message = 'Session expired. Please sign in again.']);
  @override
  String toString() => message;
}

/// Connectivity / timeout / transport failures — distinct from server errors
/// so the UI can offer a "retry" instead of a generic failure.
class NetworkException implements Exception {
  final String message;
  const NetworkException([this.message = 'Network error. Please check your connection and try again.']);
  @override
  String toString() => message;
}
