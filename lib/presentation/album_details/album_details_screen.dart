import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../widgets/track_list_tile.dart';
import '../../data/models/album.dart';
import '../../data/models/track.dart';
import '../../data/repositories/album_repository.dart';
import '../../data/repositories/track_repository.dart';
import '../../business_logic/player/player_bloc.dart';
import '../../business_logic/player/player_event.dart';

class AlbumDetailsScreen extends StatelessWidget {
  final String albumId;

  const AlbumDetailsScreen({
    super.key,
    required this.albumId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder(
        future: Future.wait([
          AlbumRepository().getAlbumById(albumId),
          TrackRepository().getTracksByAlbum(albumId),
        ]),
        builder: (context, AsyncSnapshot<List<dynamic>> snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.red,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Ошибка загрузки альбома',
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    snapshot.error?.toString() ?? 'Неизвестная ошибка',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[500],
                    ),
                  ),
                ],
              ),
            );
          }

          final album = snapshot.data![0] as Album?;
          final tracks = snapshot.data![1] as List<Track>;

          if (album == null) {
            return const Center(
              child: Text('Альбом не найден'),
            );
          }

          return CustomScrollView(
            slivers: [
              // Шапка альбома
              SliverAppBar(
                expandedHeight: 300,
                pinned: true,
                flexibleSpace: FlexibleSpaceBar(
                  title: Text(
                    album.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      // Обложка альбома
                      Image.network(
                        album.coverUrl ?? 'https://picsum.photos/300/300',
                        fit: BoxFit.cover,
                        errorBuilder: (context, error, stackTrace) {
                          return Container(
                            color: Colors.grey[300],
                            child: const Icon(
                              Icons.music_note,
                              size: 100,
                              color: Colors.grey,
                            ),
                          );
                        },
                      ),
                      // Градиент для читаемости текста
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.7),
                            ],
                          ),
                        ),
                      ),
                      // Информация об альбоме
                      Positioned(
                        bottom: 16,
                        left: 16,
                        right: 16,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              album.title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              album.artistName,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Text(
                                  '${tracks.length} треков',
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 14,
                                  ),
                                ),
                                if (album.releaseDate != null) ...[
                                  const Text(
                                    ' • ',
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                  Text(
                                    _formatDate(album.releaseDate!),
                                    style: const TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                actions: [
                  // Кнопка добавления всех треков в очередь
                  IconButton(
                    icon: const Icon(Icons.playlist_add),
                    onPressed: () {
                      if (tracks.isNotEmpty) {
                        context.read<PlayerBloc>().add(AddMultipleTracksToQueue(tracks));
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('${tracks.length} треков добавлено в очередь'),
                            backgroundColor: Colors.green,
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    },
                  ),
                  // Кнопка меню
                  IconButton(
                    icon: const Icon(Icons.more_vert),
                    onPressed: () {
                      _showAlbumMenu(context, album, tracks);
                    },
                  ),
                ],
              ),

              // Кнопки управления
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            if (tracks.isNotEmpty) {
                              context.read<PlayerBloc>().add(
                                PlayTrack(tracks.first, queue: tracks)
                              );
                            }
                          },
                          icon: const Icon(Icons.play_arrow),
                          label: const Text('Слушать'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.green,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () {
                            if (tracks.isNotEmpty) {
                              final shuffledTracks = List<Track>.from(tracks)..shuffle();
                              context.read<PlayerBloc>().add(
                                PlayTrack(shuffledTracks.first, queue: shuffledTracks)
                              );
                            }
                          },
                          icon: const Icon(Icons.shuffle),
                          label: const Text('Перемешать'),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Список треков
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final track = tracks[index];
                      return TrackListTile(
                        track: track,
                        showNumber: true,
                        number: index + 1,
                        onTap: () {
                          context.read<PlayerBloc>().add(
                            PlayTrack(track, queue: tracks)
                          );
                        },
                      );
                    },
                    childCount: tracks.length,
                  ),
                ),
              ),

              // Дополнительная информация
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Divider(),
                      const SizedBox(height: 8),
                      Text(
                        'Об альбоме',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (album.releaseDate != null) ...[
                        Text(
                          'Релиз: ${_formatDate(album.releaseDate!)}',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 4),
                      ],
                      Text(
                        'Исполнитель: ${album.artistName}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAlbumMenu(BuildContext context, Album album, List<Track> tracks) {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.playlist_add),
                title: const Text('Добавить все в очередь'),
                onTap: () {
                  Navigator.pop(context);
                  context.read<PlayerBloc>().add(AddMultipleTracksToQueue(tracks));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Альбом добавлен в очередь'),
                      backgroundColor: Colors.green,
                    ),
                  );
                },
              ),
              ListTile(
                leading: const Icon(Icons.favorite_border),
                title: const Text('Добавить в избранное'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Добавить в избранное
                },
              ),
              ListTile(
                leading: const Icon(Icons.share),
                title: const Text('Поделиться'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Поделиться альбомом
                },
              ),
            ],
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}.${date.month}.${date.year}';
  }
}