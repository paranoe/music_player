import 'dart:convert';
import 'package:crypto/crypto.dart';

class AuthMiddleware {
  static String hashPassword(String password) {
    final bytes = utf8.encode(password);
    final digest = sha256.convert(bytes);
    return digest.toString();
  }

  static bool verifyToken(String? token) {
    if (token == null || !token.startsWith('Bearer ')) {
      return false;
    }
    final tokenValue = token.substring(7);
    return tokenValue.isNotEmpty;
  }

  static String? getUserIdFromToken(String? token) {
    if (!verifyToken(token)) return null;
    // В реальном проекте декодируем JWT
    // Сейчас возвращаем тестовый ID
    return '11111111-1111-1111-1111-111111111111';
  }
}