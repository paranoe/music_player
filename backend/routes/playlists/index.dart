import 'dart:convert';
import 'package:dart_frog/dart_frog.dart';
import '../../lib/database/connection.dart';
import '../../lib/models/playlist.dart';
import '../../lib/middleware/auth.dart';

Future<Response> onRequest(RequestContext context) async {
  try {
    final db = await DatabaseConnection.connect();

    try {
      final token = context.request.headers['authorization'];
      final userId = AuthMiddleware.getUserIdFromToken(token);
      
      if (userId == null) {
        return Response.json(
          statusCode: 401,
          body: {'error': 'Unauthorized'},
        );
      }

      switch (context.request.method) {
        case HttpMethod.get:
          final result = await db.execute(
            '''SELECT 
                p.*,
                COUNT(pt.track_id) as tracks_count
              FROM playlists p
              LEFT JOIN playlist_tracks pt ON p.id = pt.playlist_id
              WHERE p.user_id = \$1
              GROUP BY p.id
              ORDER BY p.created_at DESC''',
            parameters: [userId],
          );

          final playlists = result.map((row) {
            final playlist = Playlist.fromJson({
              'id': row[0],
              'user_id': row[1],
              'title': row[2],
              'description': row[3],
              'cover_url': row[4],
              'created_at': row[5],
              'tracks_count': row[6],
            });
            return playlist.toJson();
          }).toList();

          return Response.json(body: playlists);

        case HttpMethod.post:
          final body = await context.request.json() as Map<String, dynamic>;
          final title = body['title']?.toString();
          final description = body['description']?.toString();

          if (title == null || title.isEmpty) {
            return Response.json(
              statusCode: 400,
              body: {'error': 'Title is required'},
            );
          }

          final result = await db.execute(
            '''INSERT INTO playlists (user_id, title, description) 
               VALUES (\$1, \$2, \$3)
               RETURNING *''',
            parameters: [userId, title, description],
          );

          final playlist = Playlist.fromJson({
            'id': result.first[0],
            'user_id': result.first[1],
            'title': result.first[2],
            'description': result.first[3],
            'cover_url': result.first[4],
            'created_at': result.first[5],
          });

          return Response.json(
            statusCode: 201,
            body: playlist.toJson(),
          );

        default:
          return Response.json(
            statusCode: 405,
            body: {'error': 'Method not allowed'},
          );
      }
    } finally {
      await db.close();
    }
  } catch (e) {
    return Response.json(
      statusCode: 500,
      body: {'error': 'Database error: $e'},
    );
  }
}