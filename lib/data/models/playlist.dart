class Playlist {
  final String id;
  final String title;
  final String? description;
  final String coverUrl;
  final int trackCount;
  final String creatorName;

  Playlist({
    required this.id,
    required this.title,
    this.description,
    required this.coverUrl,
    required this.trackCount,
    required this.creatorName,
  });

  factory Playlist.mock(int index) {
    final titles = [
      'Топ хитов 2024',
      'Спокойной ночи',
      'Тренировка',
      'Для души',
      'В машину'
    ];
    
    return Playlist(
      id: 'playlist_$index',
      title: titles[index % titles.length],
      description: 'Лучшие треки для любого настроения',
      coverUrl: 'https://picsum.photos/200/200?random=${index + 20}',
      trackCount: 15 + (index * 3),
      creatorName: 'Music App',
    );
  }
}