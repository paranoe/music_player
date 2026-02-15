import 'package:dart_frog/dart_frog.dart';
import '../../../lib/database/connection.dart';  // ← ../../../lib/ а не ../../
import '../../../lib/models/track.dart';        // ← ../../../lib/

Future<Response> onRequest(RequestContext context, String id) async {
  if (context.request.method != HttpMethod.get) {
    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
    );
  }

  try {
    final db = await DatabaseConnection.connect();

    try {
      final result = await db.execute(
        '''SELECT 
            t.*,
            a.name as artist_name,
            al.title as album_title,
            al.cover_url as album_cover
          FROM tracks t
          LEFT JOIN artists a ON t.artist_id = a.id
          LEFT JOIN albums al ON t.album_id = al.id
          WHERE t.id = \$1''',
        parameters: [id],
      );

      if (result.isEmpty) {
        return Response.json(
          statusCode: 404,
          body: {'error': 'Track not found'},
        );
      }

      final track = Track.fromJson({
        'id': result.first[0],
        'title': result.first[1],
        'artist_id': result.first[2],
        'album_id': result.first[3],
        'duration': result.first[4],
        'audio_url': result.first[5],
        'cover_url': result.first[6],
        'track_number': result.first[7],
        'plays_count': result.first[8],
        'created_at': result.first[9],
        'artist_name': result.first[10],
        'album_title': result.first[11],
        'album_cover': result.first[12],
      });

      return Response.json(body: track.toJson());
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