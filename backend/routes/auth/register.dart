import 'dart:convert';
import 'package:dart_frog/dart_frog.dart';
import '../../lib/database/connection.dart';
import '../../lib/models/user.dart';
import '../../lib/middleware/auth.dart';

Future<Response> onRequest(RequestContext context) async {
  // Добавляем CORS заголовки для всех ответов
  if (context.request.method == HttpMethod.options) {
    return Response(
      statusCode: 200,
      headers: {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
        'Access-Control-Allow-Headers': 'Content-Type, Authorization',
      },
    );
  }

  if (context.request.method != HttpMethod.post) {
    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
      headers: {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Methods': 'GET, POST, PUT, DELETE, OPTIONS',
        'Access-Control-Allow-Headers': 'Content-Type, Authorization',
      },
    );
  }

  try {
    final body = await context.request.json() as Map<String, dynamic>;
    
    final email = body['email']?.toString();
    final username = body['username']?.toString();
    final password = body['password']?.toString();

    if (email == null || username == null || password == null) {
      return Response.json(
        statusCode: 400,
        body: {'error': 'Email, username and password are required'},
        headers: {
          'Access-Control-Allow-Origin': '*',
        },
      );
    }

    final db = await DatabaseConnection.connect();

    try {
      // Проверяем существующего пользователя
      final existingUser = await db.execute(
        'SELECT id FROM users WHERE email = \$1 OR username = \$2',
        parameters: [email, username],
      );

      if (existingUser.isNotEmpty) {
        return Response.json(
          statusCode: 409,
          body: {'error': 'User with this email or username already exists'},
          headers: {
            'Access-Control-Allow-Origin': '*',
          },
        );
      }

      final passwordHash = AuthMiddleware.hashPassword(password);

      final result = await db.execute(
        '''INSERT INTO users (email, username, password_hash) 
           VALUES (\$1, \$2, \$3) 
           RETURNING id, email, username, avatar_url, created_at''',
        parameters: [email, username, passwordHash],
      );

      if (result.isEmpty) {
        return Response.json(
          statusCode: 500,
          body: {'error': 'Failed to create user'},
          headers: {
            'Access-Control-Allow-Origin': '*',
          },
        );
      }

      final user = User.fromJson({
        'id': result.first[0],
        'email': result.first[1],
        'username': result.first[2],
        'avatar_url': result.first[3],
        'created_at': result.first[4].toString(),
      });

      return Response.json(
        statusCode: 201,
        body: {
          'message': 'User created successfully',
          'user': user.toJson(),
        },
        headers: {
          'Access-Control-Allow-Origin': '*',
        },
      );
    } finally {
      await db.close();
    }
  } catch (e) {
    return Response.json(
      statusCode: 500,
      body: {'error': 'Server error: $e'},
      headers: {
        'Access-Control-Allow-Origin': '*',
      },
    );
  }
}