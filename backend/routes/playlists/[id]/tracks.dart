import 'dart:convert';
import 'package:dart_frog/dart_frog.dart';
import '../../../lib/database/connection.dart';
import '../../../lib/models/track.dart';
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
                t.*,
                a.name as artist_name,
                al.title as album_title,
                pt.position,
                pt.added_at
              FROM playlist_tracks pt
              JOIN tracks t ON pt.track_id = t.id
              LEFT JOIN artists a ON t.artist_id = a.id
              LEFT JOIN albums al ON t.album_id = al.id
              WHERE pt.playlist_id = \$1
              ORDER BY pt.position''',
            parameters: [id],
          );

          final tracks = result.map((row) {
            final track = Track.fromJson({
              'id': row[0],
              'title': row[1],
              'artist_id': row[2],
              'album_id': row[3],
              'duration': row[4],
              'audio_url': row[5],
              'cover_url': row[6],
              'track_number': row[7],
              'plays_count': row[8],
              'created_at': row[9],
              'artist_name': row[10],
              'album_title': row[11],
            });
            return {
              ...track.toJson(),
              'position': row[12],
              'added_at': row[13].toString(),
            };
          }).toList();

          return Response.json(body: tracks);

        case HttpMethod.post:
          final body = await context.request.json() as Map<String, dynamic>;
          final trackId = body['track_id']?.toString();

          if (trackId == null) {
            return Response.json(
              statusCode: 400,
              body: {'error': 'track_id is required'},
            );
          }

          // Получаем следующую позицию
          final positionResult = await db.execute(
            'SELECT COALESCE(MAX(position), -1) + 1 FROM playlist_tracks WHERE playlist_id = \$1',
            parameters: [id],
          );
          
          final position = positionResult.first[0];

          await db.execute(
            '''INSERT INTO playlist_tracks (playlist_id, track_id, position)
               VALUES (\$1, \$2, \$3)''',
            parameters: [id, trackId, position],
          );

          return Response.json(
            statusCode: 201,
            body: {'message': 'Track added to playlist', 'position': position},
          );

        case HttpMethod.delete:
          final body = await context.request.json() as Map<String, dynamic>;
          final trackId = body['track_id']?.toString();

          if (trackId == null) {
            return Response.json(
              statusCode: 400,
              body: {'error': 'track_id is required'},
            );
          }

          await db.execute(
            'DELETE FROM playlist_tracks WHERE playlist_id = \$1 AND track_id = \$2',
            parameters: [id, trackId],
          );

          return Response.json(
            body: {'message': 'Track removed from playlist'},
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