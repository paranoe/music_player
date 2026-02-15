class Playlist {
  final String id;
  final String userId;
  final String title;
  final String? description;
  final String? coverUrl;
  final DateTime createdAt;
  final int? tracksCount;

  Playlist({
    required this.id,
    required this.userId,
    required this.title,
    this.description,
    this.coverUrl,
    required this.createdAt,
    this.tracksCount,
  });

  factory Playlist.fromJson(Map<String, dynamic> json) {
    return Playlist(
      id: json['id'].toString(),
      userId: json['user_id'].toString(),
      title: json['title'].toString(),
      description: json['description']?.toString(),
      coverUrl: json['cover_url']?.toString(),
      createdAt: DateTime.parse(json['created_at'].toString()),
      tracksCount: json['tracks_count'] != null 
          ? int.tryParse(json['tracks_count'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'title': title,
      'description': description,
      'cover_url': coverUrl,
      'created_at': createdAt.toIso8601String(),
      'tracks_count': tracksCount,
    };
  }
}