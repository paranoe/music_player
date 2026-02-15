import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthSuccess extends AuthState {
  final String token;
  final Map<String, dynamic> user;

  const AuthSuccess({
    required this.token,
    required this.user,
  });

  @override
  List<Object?> get props => [token, user];
}

class AuthFailure extends AuthState {
  final String error;

  const AuthFailure({
    required this.error,
  });

  @override
  List<Object?> get props => [error];
}