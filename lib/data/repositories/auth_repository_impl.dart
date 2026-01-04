// lib/data/repositories/auth_repository_impl.dart
import 'package:dartz/dartz.dart';

import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/data/datasources/firebase_auth_datasource.dart';
import 'package:devstack_tasks/domain/entities/user.dart';
import 'package:devstack_tasks/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  final FirebaseAuthDataSource _dataSource;

  AuthRepositoryImpl(this._dataSource);

  @override
  Future<Either<Failure, User?>> getCurrentUser() async {
    try {
      final user = await _dataSource.getCurrentUser();
      return Right(user);
    } catch (e) {
      return Left(ServerFailure(message: 'Failed to get current user: $e'));
    }
  }

  @override
  Future<Either<Failure, User>> signInWithGithub() async {
    try {
      await _dataSource.signInWithGithub();
      final user = await _dataSource.getCurrentUser();
      if (user == null) {
        return Left(
            ServerFailure(message: 'Failed to get user after GitHub sign in'));
      }
      return Right(user);
    } catch (e) {
      return Left(ServerFailure(message: 'GitHub sign in failed: $e'));
    }
  }

  @override
  Future<Either<Failure, User>> signInWithEmail(
    String email,
    String password,
  ) async {
    try {
      await _dataSource.signInWithEmailPassword(email, password);
      final user = await _dataSource.getCurrentUser();
      if (user == null) {
        return Left(
            ServerFailure(message: 'Failed to get user after email sign in'));
      }
      return Right(user);
    } catch (e) {
      return Left(ServerFailure(message: 'Email sign in failed: $e'));
    }
  }

  @override
  Future<Either<Failure, User>> signUp(
    String email,
    String password,
    String displayName,
  ) async {
    try {
      await _dataSource.signUpWithEmailPassword(email, password);
      final user = await _dataSource.getCurrentUser();
      if (user == null) {
        return Left(ServerFailure(message: 'Failed to get user after sign up'));
      }
      return Right(user);
    } catch (e) {
      return Left(ServerFailure(message: 'Sign up failed: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> signOut() async {
    try {
      await _dataSource.signOut();
      return Right(null);
    } catch (e) {
      return Left(ServerFailure(message: 'Sign out failed: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> resetPassword(String email) async {
    try {
      await _dataSource.sendPasswordResetEmail(email);
      return Right(null);
    } catch (e) {
      return Left(ServerFailure(message: 'Password reset failed: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> updateProfile({
    String? displayName,
    String? photoUrl,
  }) async {
    // Placeholder implementation
    return Right(null);
  }

  @override
  Stream<Either<Failure, User?>> get userStream {
    return _dataSource.watchCurrentUser.map((user) => Right(user));
  }

  @override
  Future<Either<Failure, bool>> isAuthenticated() async {
    try {
      final isAuth = await _dataSource.isAuthenticated();
      return Right(isAuth);
    } catch (e) {
      return Left(ServerFailure(message: 'Authentication check failed: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount() async {
    try {
      await _dataSource.deleteAccount();
      return Right(null);
    } catch (e) {
      return Left(ServerFailure(message: 'Account deletion failed: $e'));
    }
  }
}
