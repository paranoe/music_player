import 'dart:convert';
import 'package:dart_frog/dart_frog.dart';
import '../../../lib/database/connection.dart';
import '../../../lib/models/playlist.dart';
import '../../../lib/middleware/auth.dart';

Future<Response> onRequest(RequestContext context, String id) async {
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

      // Проверяем, принадлежит ли плейлист пользователю
      final checkResult = await db.execute(
        'SELECT id FROM playlists WHERE id = \$1 AND user_id = \$2',
        parameters: [id, userId],
      );

      if (checkResult.isEmpty) {
        return Response.json(
          statusCode: 404,
          body: {'error': 'Playlist not found'},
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
              WHERE p.id = \$1
              GROUP BY p.id''',
            parameters: [id],
          );

          final playlist = Playlist.fromJson({
            'id': result.first[0],
            'user_id': result.first[1],
            'title': result.first[2],
            'description': result.first[3],
            'cover_url': result.first[4],
            'created_at': result.first[5],
            'tracks_count': result.first[6],
          });

          return Response.json(body: playlist.toJson());

        case HttpMethod.put:
          final body = await context.request.json() as Map<String, dynamic>;
          final title = body['title']?.toString();
          final description = body['description']?.toString();
          final coverUrl = body['cover_url']?.toString();

          final result = await db.execute(
            '''UPDATE playlists 
               SET title = COALESCE(\$1, title),
                   description = COALESCE(\$2, description),
                   cover_url = COALESCE(\$3, cover_url)
               WHERE id = \$4
               RETURNING *''',
            parameters: [title, description, coverUrl, id],
          );

          final playlist = Playlist.fromJson({
            'id': result.first[0],
            'user_id': result.first[1],
            'title': result.first[2],
            'description': result.first[3],
            'cover_url': result.first[4],
            'created_at': result.first[5],
          });

          return Response.json(body: playlist.toJson());

        case HttpMethod.delete:
          await db.execute(
            'DELETE FROM playlists WHERE id = \$1',
            parameters: [id],
          );

          return Response.json(
            statusCode: 200,
            body: {'message': 'Playlist deleted successfully'},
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