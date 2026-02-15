import 'package:dart_frog/dart_frog.dart';
import '../../../lib/database/connection.dart';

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
        'SELECT * FROM artists WHERE id = \$1',
        parameters: [id],
      );

      if (result.isEmpty) {
        return Response.json(
          statusCode: 404,
          body: {'error': 'Artist not found'},
        );
      }

      final stats = await db.execute(
        '''SELECT 
            (SELECT COUNT(*) FROM albums WHERE artist_id = \$1) as albums_count,
            (SELECT COUNT(*) FROM tracks WHERE artist_id = \$1) as tracks_count''',
        parameters: [id],
      );

      return Response.json(body: {
        'id': result.first[0].toString(),
        'name': result.first[1].toString(),
        'bio': result.first[2]?.toString(),
        'avatar_url': result.first[3]?.toString(),
        'albums_count': stats.first[0],
        'tracks_count': stats.first[1],
      });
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