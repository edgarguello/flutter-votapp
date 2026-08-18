import 'package:equatable/equatable.dart';

/// Base type returned on the left side of Either in every repository method
/// that can fail. The message is user-facing, so it is written in Spanish.
sealed class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Error de conexión con el servidor']);
}

final class AuthFailure extends Failure {
  const AuthFailure([super.message = 'Error de autenticación']);
}

final class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'No tenés permiso para esta acción']);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'No se encontró el recurso solicitado']);
}
