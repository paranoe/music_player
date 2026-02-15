class Track {
  final String id;
  final String title;
  final String artistId;
  final String artistName;
  final String? albumId;
  final String? albumTitle;
  final int duration;
  final String audioUrl;
  final String coverUrl;
  final bool isFavorite;

  Track({
    required this.id,
    required this.title,
    required this.artistId,
    required this.artistName,
    this.albumId,
    this.albumTitle,
    required this.duration,
    required this.audioUrl,
    required this.coverUrl,
    this.isFavorite = false,
  });

  factory Track.fromJson(Map<String, dynamic> json) {
    return Track(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Без названия',
      artistId: json['artist_id']?.toString() ?? '',
      artistName: json['artist_name']?.toString() ?? 'Неизвестный исполнитель',
      albumId: json['album_id']?.toString(),
      albumTitle: json['album_title']?.toString(),
      duration: json['duration'] is int 
          ? json['duration'] 
          : int.tryParse(json['duration'].toString()) ?? 0,
      audioUrl: json['audio_url']?.toString() ?? '',
      coverUrl: json['cover_url']?.toString() ?? 'https://picsum.photos/200/200',
      isFavorite: json['is_favorite'] == true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist_id': artistId,
      'artist_name': artistName,
      'album_id': albumId,
      'album_title': albumTitle,
      'duration': duration,
      'audio_url': audioUrl,
      'cover_url': coverUrl,
      'is_favorite': isFavorite,
    };
  }

  factory Track.mock(int index) {
    final artists = ['The Weeknd', 'Drake', 'Taylor Swift', 'Ed Sheeran', 'Ariana Grande'];
    final titles = [
      'Blinding Lights', 
      'One Dance', 
      'Anti-Hero', 
      'Shape of You', 
      '7 rings'
    ];
    final covers = [
      'https://picsum.photos/200/200?random=1',
      'https://picsum.photos/200/200?random=2',
      'https://picsum.photos/200/200?random=3',
      'https://picsum.photos/200/200?random=4',
      'https://picsum.photos/200/200?random=5',
    ];
    
    return Track(
      id: 'track_$index',
      title: titles[index % titles.length],
      artistId: 'artist_${index % artists.length}',
      artistName: artists[index % artists.length],
      albumId: 'album_$index',
      albumTitle: 'Album ${index + 1}',
      duration: 180 + (index * 30),
      audioUrl: 'https://example.com/audio_$index.mp3',
      coverUrl: covers[index % covers.length],
      isFavorite: index % 3 == 0,
    );
  }
}