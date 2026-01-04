// lib/presentation/blocs/auth/auth_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:devstack_tasks/domain/repositories/auth_repository.dart';
import 'package:devstack_tasks/core/error/failures.dart';
import 'package:devstack_tasks/presentation/blocs/auth/auth_event.dart';
import 'package:devstack_tasks/presentation/blocs/auth/auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthRepository _repository;

  AuthBloc(this._repository) : super(const AuthState()) {
    on<AuthCheckStatus>(_onCheckStatus);
    on<AuthSignIn>(_onSignIn);
    on<AuthSignInWithGithub>(_onSignInWithGithub);
    on<AuthSignInWithEmail>(_onSignInWithEmail);
    on<AuthSignUp>(_onSignUp);
    on<AuthSignOut>(_onSignOut);
    on<AuthResetPassword>(_onResetPassword);
    on<AuthUpdateProfile>(_onUpdateProfile);
    on<AuthDeleteAccount>(_onDeleteAccount);
    on<AuthErrorCleared>(_onErrorCleared);

    _listenToAuthChanges();
  }

  void _listenToAuthChanges() {
    _repository.userStream.listen((result) {
      result.fold(
        (failure) => emit(state.copyWith(
          status: AuthStatus.unauthenticated,
          error: _mapFailureToMessage(failure),
        )),
        (user) {
          if (user != null) {
            emit(state.copyWith(
              user: user,
              status: AuthStatus.authenticated,
              error: null,
            ));
          } else {
            emit(state.copyWith(
              user: null,
              status: AuthStatus.unauthenticated,
            ));
          }
        },
      );
    });
  }

  Future<void> _onCheckStatus(
    AuthCheckStatus event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading, error: null));

    final result = await _repository.getCurrentUser();

    result.fold(
      (failure) => emit(state.copyWith(
        status: AuthStatus.unauthenticated,
        error: _mapFailureToMessage(failure),
      )),
      (user) {
        if (user != null) {
          emit(state.copyWith(
            user: user,
            status: AuthStatus.authenticated,
          ));
        } else {
          emit(state.copyWith(status: AuthStatus.unauthenticated));
        }
      },
    );
  }

  Future<void> _onSignIn(AuthSignIn event, Emitter<AuthState> emit) async {
    emit(state.copyWith(isLoading: true, error: null));

    final result = await _repository.signInWithGithub();

    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        status: AuthStatus.unauthenticated,
        error: _mapFailureToMessage(failure),
      )),
      (user) => emit(state.copyWith(
        isLoading: false,
        user: user,
        status: AuthStatus.authenticated,
        successMessage: 'Welcome, ${user.displayName}!',
      )),
    );
  }

  Future<void> _onSignInWithGithub(
    AuthSignInWithGithub event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, error: null));

    final result = await _repository.signInWithGithub();

    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        status: AuthStatus.unauthenticated,
        error: _mapFailureToMessage(failure),
      )),
      (user) => emit(state.copyWith(
        isLoading: false,
        user: user,
        status: AuthStatus.authenticated,
        successMessage: 'Signed in with GitHub as ${user.displayName}',
      )),
    );
  }

  Future<void> _onSignInWithEmail(
    AuthSignInWithEmail event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, error: null));

    final result = await _repository.signInWithEmail(
      event.email,
      event.password,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        status: AuthStatus.unauthenticated,
        error: _mapFailureToMessage(failure),
      )),
      (user) => emit(state.copyWith(
        isLoading: false,
        user: user,
        status: AuthStatus.authenticated,
        successMessage: 'Welcome back, ${user.displayName ?? user.email}!',
      )),
    );
  }

  Future<void> _onSignUp(AuthSignUp event, Emitter<AuthState> emit) async {
    emit(state.copyWith(isLoading: true, error: null));

    final result = await _repository.signUp(
      event.email,
      event.password,
      event.displayName,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        status: AuthStatus.unauthenticated,
        error: _mapFailureToMessage(failure),
      )),
      (user) => emit(state.copyWith(
        isLoading: false,
        user: user,
        status: AuthStatus.authenticated,
        successMessage: 'Account created! Welcome, ${user.displayName}!',
      )),
    );
  }

  Future<void> _onSignOut(AuthSignOut event, Emitter<AuthState> emit) async {
    emit(state.copyWith(isLoading: true, error: null));

    final result = await _repository.signOut();

    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        error: _mapFailureToMessage(failure),
      )),
      (_) => emit(state.copyWith(
        isLoading: false,
        user: null,
        status: AuthStatus.unauthenticated,
        successMessage: 'Signed out successfully',
      )),
    );
  }

  Future<void> _onResetPassword(
    AuthResetPassword event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(isLoading: true, error: null));

    final result = await _repository.resetPassword(event.email);

    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        error: _mapFailureToMessage(failure),
      )),
      (_) => emit(state.copyWith(
        isLoading: false,
        successMessage: 'Password reset email sent! Check your inbox.',
      )),
    );
  }

  Future<void> _onUpdateProfile(
    AuthUpdateProfile event,
    Emitter<AuthState> emit,
  ) async {
    final currentUser = state.user;
    if (currentUser == null) return;

    emit(state.copyWith(isLoading: true, error: null));

    final result = await _repository.updateProfile(
      displayName: event.displayName,
      photoUrl: event.avatarUrl,
    );

    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        error: _mapFailureToMessage(failure),
      )),
      (_) {
        final updatedUser = currentUser.copyWith(
          displayName: event.displayName ?? currentUser.displayName,
          avatarUrl: event.avatarUrl ?? currentUser.avatarUrl,
        );
        emit(state.copyWith(
          isLoading: false,
          user: updatedUser,
          successMessage: 'Profile updated successfully',
        ));
      },
    );
  }

  Future<void> _onDeleteAccount(
    AuthDeleteAccount event,
    Emitter<AuthState> emit,
  ) async {
    final currentUser = state.user;
    if (currentUser == null) return;

    emit(state.copyWith(isLoading: true, error: null, successMessage: null));

    final result = await _repository.deleteAccount();

    result.fold(
      (failure) => emit(state.copyWith(
        isLoading: false,
        error: _mapFailureToMessage(failure),
      )),
      (_) => emit(state.copyWith(
        isLoading: false,
        user: null,
        status: AuthStatus.unauthenticated,
        successMessage: 'Account deleted successfully',
      )),
    );
  }

  void _onErrorCleared(AuthErrorCleared event, Emitter<AuthState> emit) {
    emit(state.copyWith(error: null));
  }

  String _mapFailureToMessage(Failure failure) {
    switch (failure) {
      case ServerFailure():
        return 'Server error. Please try again.';
      case NetworkFailure():
        return 'No internet connection. Check your network.';
      case ValidationFailure():
        return 'Please check your input and try again.';
      case AuthFailure():
        return failure.message;
      case UnauthorizedFailure():
        return 'Unauthorized access. Please sign in again.';
      case DatabaseFailure():
        return 'Database error. Please try again.';
      default:
        return 'An unexpected error occurred.';
    }
  }
}
