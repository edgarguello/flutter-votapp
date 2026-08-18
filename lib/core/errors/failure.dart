import 'package:equatable/equatable.dart';

import '../constants/app_strings.dart';

/// Base type returned on the left side of Either in every repository method
/// that can fail. The message is user-facing, so it comes from ErrorMessages.
sealed class Failure extends Equatable {
  final String message;
  const Failure(this.message);

  @override
  List<Object> get props => [message];
}

final class ServerFailure extends Failure {
  const ServerFailure([super.message = ErrorMessages.server]);
}

final class AuthFailure extends Failure {
  const AuthFailure([super.message = ErrorMessages.auth]);
}

final class PermissionFailure extends Failure {
  const PermissionFailure([super.message = ErrorMessages.permission]);
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = ErrorMessages.notFound]);
}
