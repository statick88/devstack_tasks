// lib/presentation/blocs/auth/auth_state.dart
import 'package:equatable/equatable.dart';
import 'package:devstack_tasks/domain/entities/user.dart';

enum AuthStatus { unknown, authenticated, unauthenticated, loading }

class AuthState extends Equatable {
  final User? user;
  final AuthStatus status;
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const AuthState({
    this.user,
    this.status = AuthStatus.unknown,
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  bool get isAuthenticated => status == AuthStatus.authenticated;

  bool get isUnauthenticated => status == AuthStatus.unauthenticated;

  bool get isLoadingState => status == AuthStatus.loading || isLoading;

  String? get userId => user?.id;

  String? get userDisplayName => user?.displayName ?? user?.email;

  String? get userAvatarUrl => user?.avatarUrl;

  int get userPoints => user?.points ?? 0;

  int get userLevel => user?.level ?? 1;

  String get userLevelName {
    switch (userLevel) {
      case 5:
        return 'Grandmaster';
      case 4:
        return 'Master';
      case 3:
        return 'Expert';
      case 2:
        return 'Developer';
      default:
        return 'Junior';
    }
  }

  AuthState copyWith({
    User? user,
    AuthStatus? status,
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return AuthState(
      user: user ?? this.user,
      status: status ?? this.status,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      successMessage: successMessage ?? this.successMessage,
    );
  }

  @override
  List<Object?> get props => [
        user,
        status,
        isLoading,
        error,
        successMessage,
      ];
}
