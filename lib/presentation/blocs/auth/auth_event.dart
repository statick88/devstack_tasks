// lib/presentation/blocs/auth/auth_event.dart
import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AuthCheckStatus extends AuthEvent {
  const AuthCheckStatus();

  @override
  List<Object?> get props => [];
}

class AuthSignIn extends AuthEvent {
  const AuthSignIn();

  @override
  List<Object?> get props => [];
}

class AuthSignInWithGithub extends AuthEvent {
  const AuthSignInWithGithub();

  @override
  List<Object?> get props => [];
}

class AuthSignInWithEmail extends AuthEvent {
  final String email;
  final String password;
  const AuthSignInWithEmail({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}

class AuthSignUp extends AuthEvent {
  final String email;
  final String password;
  final String displayName;
  const AuthSignUp({
    required this.email,
    required this.password,
    required this.displayName,
  });

  @override
  List<Object?> get props => [email, password, displayName];
}

class AuthSignOut extends AuthEvent {
  const AuthSignOut();

  @override
  List<Object?> get props => [];
}

class AuthResetPassword extends AuthEvent {
  final String email;
  const AuthResetPassword(this.email);

  @override
  List<Object?> get props => [email];
}

class AuthUpdateProfile extends AuthEvent {
  final String? displayName;
  final String? avatarUrl;
  const AuthUpdateProfile({this.displayName, this.avatarUrl});

  @override
  List<Object?> get props => [displayName, avatarUrl];
}

class AuthDeleteAccount extends AuthEvent {
  const AuthDeleteAccount();

  @override
  List<Object?> get props => [];
}

class AuthErrorCleared extends AuthEvent {
  const AuthErrorCleared();

  @override
  List<Object?> get props => [];
}
