import '../models/playlist.dart';
import '../models/track.dart';

class PlaylistRepository {
  // Получить все плейлисты пользователя
  Future<List<Playlist>> getUserPlaylists() async {
    await Future.delayed(const Duration(milliseconds: 500));
    
    return List.generate(5, (index) => Playlist.mock(index));
  }

  // Получить треки плейлиста
  Future<List<Track>> getPlaylistTracks(String playlistId) async {
    await Future.delayed(const Duration(milliseconds: 700));
    
    return List.generate(12, (index) => Track.mock(index));
  }
}