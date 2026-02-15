import 'package:dart_frog/dart_frog.dart';
import '../../../lib/database/connection.dart';
import '../../../lib/models/track.dart';

Future<Response> onRequest(RequestContext context, String id) async {
  // Разрешаем CORS
  if (context.request.method == HttpMethod.options) {
    return Response(
      statusCode: 200,
      headers: {
        'Access-Control-Allow-Origin': '*',
        'Access-Control-Allow-Methods': 'GET, OPTIONS',
        'Access-Control-Allow-Headers': 'Content-Type',
      },
    );
  }

  if (context.request.method != HttpMethod.get) {
    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
      headers: {'Access-Control-Allow-Origin': '*'},
    );
  }

  try {
    final db = await DatabaseConnection.connect();

    try {
      final result = await db.execute(
        '''SELECT 
            t.*,
            a.name as artist_name
          FROM tracks t
          LEFT JOIN artists a ON t.artist_id = a.id
          WHERE t.album_id = \$1
          ORDER BY t.track_number''',
        parameters: [id],
      );

      final tracks = result.map((row) {
        return Track.fromJson({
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
        });
      }).toList();

      return Response.json(
        body: tracks.map((t) => t.toJson()).toList(),
        headers: {'Access-Control-Allow-Origin': '*'},
      );
    } finally {
      await db.close();
    }
  } catch (e) {
    return Response.json(
      statusCode: 500,
      body: {'error': 'Database error: $e'},
      headers: {'Access-Control-Allow-Origin': '*'},
    );
  }
}