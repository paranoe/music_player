import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/album.dart';

class AlbumRepository {
  final String baseUrl = 'http://127.0.0.1:8080';

  Future<List<Album>> getAllAlbums() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/albums'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final List<dynamic> jsonData = json.decode(response.body);
        return jsonData.map((json) => Album.fromJson(json as Map<String, dynamic>)).toList();
      } else {
        print('Failed to load albums: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('Error loading albums: $e');
      return [];
    }
  }

  Future<Album?> getAlbumById(String id) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/albums/$id'),
        headers: {'Content-Type': 'application/json'},
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> jsonData = json.decode(response.body);
        return Album.fromJson(jsonData);
      }
      return null;
    } catch (e) {
      print('Error loading album: $e');
      return null;
    }
  }
}