// Failure base class
abstract class Failure {
  final String message;
  final dynamic cause;

  const Failure({required this.message, this.cause});

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is Failure && message == other.message;

  @override
  int get hashCode => message.hashCode;
}

// Specific failures
class ServerFailure extends Failure {
  const ServerFailure({super.cause, super.message = 'Server error occurred'});
}

class NetworkFailure extends Failure {
  const NetworkFailure({super.cause, super.message = 'No internet connection'});
}

class NotFoundFailure extends Failure {
  const NotFoundFailure({super.cause, super.message = 'Resource not found'});
}

class ValidationFailure extends Failure {
  const ValidationFailure({super.cause, super.message = 'Validation error'});
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure({
    super.cause,
    super.message = 'Unauthorized access',
  });
}

class AuthFailure extends Failure {
  const AuthFailure({super.cause, super.message = 'Authentication failed'});
}

class SyncFailure extends Failure {
  const SyncFailure({super.cause, super.message = 'Sync operation failed'});
}

class DatabaseFailure extends Failure {
  const DatabaseFailure(
      {super.cause, super.message = 'Database operation failed'});
}
