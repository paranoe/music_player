import 'package:dart_frog/dart_frog.dart';

Response onRequest(RequestContext context) {
  return Response.json(body: {
    'message': 'Music Player API',
    'version': '1.0.0',
    'endpoints': [
      '/auth/register - POST',
      '/auth/login - POST',
      '/tracks - GET',
      '/tracks/[id] - GET',
      '/albums - GET',
      '/albums/[id] - GET',
      '/albums/[id]/tracks - GET',
      '/artists/[id] - GET',
      '/artists/[id]/tracks - GET',
      '/playlists - GET, POST',
      '/playlists/[id] - GET, PUT, DELETE',
      '/playlists/[id]/tracks - GET, POST, DELETE',
    ]
  });
}