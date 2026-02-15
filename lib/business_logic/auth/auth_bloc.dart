import 'dart:convert';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final String baseUrl = 'http://127.0.0.1:8080';

  AuthBloc() : super(const AuthInitial()) {
    on<LoginRequested>(_onLoginRequested);
    on<RegisterRequested>(_onRegisterRequested);
    on<CheckAuthStatus>(_onCheckAuthStatus);
    on<LogoutRequested>(_onLogoutRequested);
  }

  Future<void> _onLoginRequested(
    LoginRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    
    if (event.email.isEmpty || event.password.isEmpty) {
      emit(const AuthFailure(error: 'Введите email и пароль'));
      return;
    }
    
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/login'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': event.email,
          'password': event.password,
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 200) {
        emit(AuthSuccess(
          token: data['token'] ?? '',
          user: data['user'] ?? {},
        ));
      } else {
        emit(AuthFailure(
          error: data['error'] ?? 'Ошибка входа',
        ));
      }
    } catch (e) {
      emit(AuthFailure(error: 'Ошибка соединения: $e'));
    }
  }

  Future<void> _onRegisterRequested(
    RegisterRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    
    if (event.email.isEmpty || event.username.isEmpty || event.password.isEmpty) {
      emit(const AuthFailure(error: 'Заполните все поля'));
      return;
    }
    
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/auth/register'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({
          'email': event.email,
          'username': event.username,
          'password': event.password,
        }),
      );

      final data = json.decode(response.body);

      if (response.statusCode == 201) {
        emit(AuthSuccess(
          token: '',
          user: data['user'] ?? {},
        ));
      } else {
        emit(AuthFailure(
          error: data['error'] ?? 'Ошибка регистрации',
        ));
      }
    } catch (e) {
      emit(AuthFailure(error: 'Ошибка соединения: $e'));
    }
  }

  void _onCheckAuthStatus(
    CheckAuthStatus event,
    Emitter<AuthState> emit,
  ) {
    // TODO: Проверить сохраненный токен
    emit(const AuthInitial());
  }

  void _onLogoutRequested(
    LogoutRequested event,
    Emitter<AuthState> emit,
  ) {
    // TODO: Очистить токен
    emit(const AuthInitial());
  }
}