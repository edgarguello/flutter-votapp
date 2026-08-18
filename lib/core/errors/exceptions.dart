/// Thrown by data sources only. Repositories catch these and map them to Failure.
class ServerException implements Exception {
  final String message;
  const ServerException(this.message);
}

class AuthException implements Exception {
  final String code;
  final String message;
  const AuthException({required this.code, required this.message});
}

class PermissionException implements Exception {
  final String message;
  const PermissionException(this.message);
}
