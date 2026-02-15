class Album {
  final String id;
  final String title;
  final String artistId;
  final String artistName;
  final String? coverUrl;
  final DateTime? releaseDate;  // ← ДОБАВЬ ЭТО ПОЛЕ
  final DateTime createdAt;

  Album({
    required this.id,
    required this.title,
    required this.artistId,
    required this.artistName,
    this.coverUrl,
    this.releaseDate,           // ← ДОБАВЬ В КОНСТРУКТОР
    required this.createdAt,
  });

  factory Album.fromJson(Map<String, dynamic> json) {
    return Album(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      artistId: json['artist_id']?.toString() ?? '',
      artistName: json['artist_name']?.toString() ?? '',
      coverUrl: json['cover_url']?.toString(),
      releaseDate: json['release_date'] != null 
          ? DateTime.tryParse(json['release_date'].toString())
          : null,
      createdAt: DateTime.parse(json['created_at']?.toString() ?? DateTime.now().toIso8601String()),
    );
  }

  factory Album.mock(int index) {
    return Album(
      id: 'album_$index',
      title: 'Album $index',
      artistId: 'artist_$index',
      artistName: 'Artist $index',
      coverUrl: 'https://picsum.photos/200/200?random=$index',
      releaseDate: DateTime.now().subtract(Duration(days: index * 30)),
      createdAt: DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'artist_id': artistId,
      'artist_name': artistName,
      'cover_url': coverUrl,
      'release_date': releaseDate?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
    };
  }
}