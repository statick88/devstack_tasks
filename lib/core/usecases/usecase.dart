import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';

abstract class UseCase<T, Params> {
  Future<Either<Failure, T>> call(Params params);
}

class NoParams {
  const NoParams();
}

// Use case without parameters
abstract class UseCaseNoParams<T> {
  Future<Either<Failure, T>> call();
}
