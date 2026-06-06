import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthState {}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class AuthAuthenticated extends AuthState {
  final User user;
  AuthAuthenticated(this.user);
}

class AuthUnauthenticated extends AuthState {}

class AuthUnverified extends AuthState {
  final User user;
  AuthUnverified(this.user);
}

class AuthError extends AuthState {
  final String errorCode; // E.g., 'user-not-found', 'wrong-password'
  final String? message;  // Fallback message if needed

  AuthError(this.errorCode, {this.message});
}
