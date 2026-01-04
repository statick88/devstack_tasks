// lib/domain/repositories/auth_repository.dart
import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/domain/entities/user.dart';

abstract class AuthRepository {
  Future<Either<Failure, User?>> getCurrentUser();
  Future<Either<Failure, User>> signInWithGithub();
  Future<Either<Failure, User>> signInWithEmail(String email, String password);
  Future<Either<Failure, User>> signUp(
      String email, String password, String displayName);
  Future<Either<Failure, void>> signOut();
  Future<Either<Failure, void>> resetPassword(String email);
  Future<Either<Failure, void>> updateProfile(
      {String? displayName, String? photoUrl});
  Stream<Either<Failure, User?>> get userStream;
  Future<Either<Failure, bool>> isAuthenticated();
  Future<Either<Failure, void>> deleteAccount();
}
