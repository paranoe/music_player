import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/track.dart';

class TrackRepository {
  final String baseUrl = 'http://127.0.0.1:8080';

  Future<List<Track>> getAllTracks() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/tracks'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Track.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error loading tracks: $e');
      return [];
    }
  }

  Future<List<Track>> getTracksByAlbum(String albumId) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/albums/$albumId/tracks'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Track.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        return [];
      }
    } catch (e) {
      print('Error loading album tracks: $e');
      return [];
    }
  }

  Future<List<Track>> getPopularTracks() async {
    final tracks = await getAllTracks();
    return tracks;
  }

  Future<List<Track>> getRecentlyPlayed() async {
    final tracks = await getAllTracks();
    return tracks.length > 6 ? tracks.sublist(0, 6) : tracks;
  }

  Future<Track?> getTrackById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/tracks/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return Track.fromJson(jsonData);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<List<Track>> searchTracks(String query) async {
    if (query.isEmpty) return [];
    
    try {
      final allTracks = await getAllTracks();
      return allTracks.where((track) => 
        track.title.toLowerCase().contains(query.toLowerCase()) ||
        track.artistName.toLowerCase().contains(query.toLowerCase())
      ).toList();
    } catch (e) {
      return [];
    }
  }
}