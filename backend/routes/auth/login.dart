import 'dart:convert';
import 'package:dart_frog/dart_frog.dart';
import '../../lib/database/connection.dart';
import '../../lib/middleware/auth.dart';

Future<Response> onRequest(RequestContext context) async {
  // OPTIONS запрос для CORS preflight
  if (context.request.method == HttpMethod.options) {
    return Response(
      statusCode: 200,
      headers: {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Methods': 'POST, OPTIONS',
        'Access-Control-Allow-Headers': 'Content-Type',
      },
    );
  }

  if (context.request.method != HttpMethod.post) {
    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
    );
  }

  try {
    final body = await context.request.json() as Map<String, dynamic>;
    
    final email = body['email']?.toString();
    final password = body['password']?.toString();

    if (email == null || password == null) {
      return Response.json(
        statusCode: 400,
        body: {'error': 'Email and password are required'},
      );
    }

    final db = await DatabaseConnection.connect();

    try {
      final result = await db.execute(
        '''SELECT id, email, username, avatar_url, created_at, password_hash 
           FROM users WHERE email = \$1''',
        parameters: [email],
      );

      if (result.isEmpty) {
        return Response.json(
          statusCode: 401,
          body: {'error': 'Invalid credentials'},
        );
      }

      final passwordHash = AuthMiddleware.hashPassword(password);
      
      if (result.first[5] != passwordHash) {
        return Response.json(
          statusCode: 401,
          body: {'error': 'Invalid credentials'},
        );
      }

      final token = 'simple_token_${result.first[0]}';

      return Response.json(body: {
        'message': 'Login successful',
        'token': token,
        'user': {
          'id': result.first[0].toString(),
          'email': result.first[1].toString(),
          'username': result.first[2].toString(),
          'avatar_url': result.first[3]?.toString(),
          'created_at': result.first[4].toString(),
        },
      });
    } finally {
      await db.close();
    }
  } catch (e) {
    return Response.json(
      statusCode: 500,
      body: {'error': 'Server error: $e'},
    );
  }
}