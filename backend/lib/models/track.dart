class Track {
  final String id;
  final String title;
  final String artistId;
  final String artistName;
  final String? albumId;
  final String? albumTitle;

  /// duration в секундах (если у тебя в БД ms — конвертируй)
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

  /// ✅ Нужно для Response.json(...) в Dart Frog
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

  /// Опционально: если будешь собирать Track из JSON (например админка/seed)
  factory Track.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v) {
      if (v is int) return v;
      if (v is double) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? 0;
    }

    return Track(
      id: (json['id'] ?? '').toString(),
      title: (json['title'] ?? '').toString(),
      artistId: (json['artist_id'] ?? json['artistId'] ?? '').toString(),
      artistName: (json['artist_name'] ?? json['artistName'] ?? '').toString(),
      albumId: (json['album_id'] ?? json['albumId'])?.toString(),
      albumTitle: (json['album_title'] ?? json['albumTitle'])?.toString(),
      duration: parseInt(json['duration'] ?? json['duration_ms'] ?? json['durationMs'] ?? 0),
      audioUrl: (json['audio_url'] ?? json['audioUrl'] ?? '').toString(),
      coverUrl: (json['cover_url'] ?? json['coverUrl'] ?? '').toString(),
      isFavorite: (json['is_favorite'] ?? json['isFavorite'] ?? false) as bool,
    );
  }

  /// Опционально: если получаешь строки из Postgres (query result)
  /// row: [id, title, artist_id, artist_name, album_id, album_title, duration, audio_url, cover_url]
  factory Track.fromRow(List<dynamic> row) {
    int parseInt(dynamic v) {
      if (v is int) return v;
      if (v is double) return v.toInt();
      return int.tryParse(v?.toString() ?? '') ?? 0;
    }

    return Track(
      id: row[0].toString(),
      title: row[1].toString(),
      artistId: row[2].toString(),
      artistName: row[3].toString(),
      albumId: row[4]?.toString(),
      albumTitle: row[5]?.toString(),
      duration: parseInt(row[6]),
      audioUrl: row[7].toString(),
      coverUrl: row[8].toString(),
      isFavorite: false,
    );
  }
}
