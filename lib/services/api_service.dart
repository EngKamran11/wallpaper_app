import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/wallpaper_model.dart';

class ApiService {
  static const String apiKey = "SEbm6tS5yx5oAZ7O7kkH097BW12brrAGDGDLdbCYJM3DPW4AfBHwNZKH";

  Future<List<Wallpaper>> searchWallpaper(String query) async {
    final uri = Uri.https('api.pexels.com', '/v1/search', {
      'query': query,
      'per_page': '30',
    });
    return _getWallpapers(uri);
  }

  Future<List<Wallpaper>> getFeaturedWallpapers() {
    final uri = Uri.https('api.pexels.com', '/v1/curated', {
      'per_page': '30',
    });
    return _getWallpapers(uri);
  }

  Future<List<Wallpaper>> _getWallpapers(Uri uri) async {
    final response = await http.get(uri, headers: {'Authorization': apiKey});

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      final photos = data['photos'] as List<dynamic>;
      return photos
          .map((photo) => Wallpaper.fromJson(photo as Map<String, dynamic>))
          .toList();
    }

    throw Exception('Could not load wallpapers (${response.statusCode})');
  }
}
