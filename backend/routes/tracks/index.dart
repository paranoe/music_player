import 'package:dart_frog/dart_frog.dart';
import '../../lib/database/connection.dart';
import '../../lib/models/track.dart';

Future<Response> onRequest(RequestContext context) async {
  if (context.request.method != HttpMethod.get) {
    return Response.json(
      statusCode: 405,
      body: {'error': 'Method not allowed'},
    );
  }

  try {
    final db = await DatabaseConnection.connect();

    try {
      final uri = context.request.uri;
      final limit = int.tryParse(uri.queryParameters['limit'] ?? '50') ?? 50;
      final offset = int.tryParse(uri.queryParameters['offset'] ?? '0') ?? 0;

      final result = await db.execute(
        '''SELECT 
            t.*,
            a.name as artist_name,
            al.title as album_title,
            al.cover_url as album_cover
          FROM tracks t
          LEFT JOIN artists a ON t.artist_id = a.id
          LEFT JOIN albums al ON t.album_id = al.id
          ORDER BY t.created_at DESC
          LIMIT \$1 OFFSET \$2''',  // ← Экранируем $ как \$
        parameters: [limit, offset],
      );

      final tracks = result.map((row) => Track.fromJson({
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
        'album_cover': row[12],
      })).toList();

      return Response.json(body: tracks.map((t) => t.toJson()).toList());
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